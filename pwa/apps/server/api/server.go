// Package api is the HTTP API of FORGE and the server of the built PWA.
// The contract is defined in packages/domain/src/api.ts.
package api

import (
	"context"
	"encoding/json"
	"errors"
	"fmt"
	"forge/server/domain"
	"io"
	"log/slog"
	"net"
	"net/http"
	"net/url"
	"regexp"
	"runtime/debug"
	"strings"
	"sync"
	"time"

	"github.com/jackc/pgx/v5"
	"github.com/jackc/pgx/v5/pgconn"
)

// DB is a pool or a transaction.
type DB interface {
	Exec(ctx context.Context, sql string, args ...any) (pgconn.CommandTag, error)
	Query(ctx context.Context, sql string, args ...any) (pgx.Rows, error)
	QueryRow(ctx context.Context, sql string, args ...any) pgx.Row
	Begin(ctx context.Context) (pgx.Tx, error)
}

// inTx runs fn in a transaction (a savepoint when db already is one).
func inTx[T any](ctx context.Context, db DB, fn func(tx DB) (T, error)) (T, error) {
	var out T
	err := pgx.BeginFunc(ctx, db, func(tx pgx.Tx) error {
		var err error
		out, err = fn(tx)
		return err
	})
	return out, err
}

type Config struct {
	SecureCookies     bool
	AllowRegistration bool
	// WebDir is the built PWA to serve; empty or missing disables it.
	WebDir string
	// RateLimit limits sign-in and registration attempts per client IP.
	RateLimit bool
	// TrustProxy: the server runs behind one reverse proxy (Coolify's Traefik)
	// that appends the client address to X-Forwarded-For. Its last entry is
	// then the client IP; earlier entries are client-supplied and ignored.
	// Without it, X-Forwarded-For is ignored and the TCP peer is used.
	TrustProxy bool
	// Push sends Web Push alerts; nil disables them.
	Push *Push
	Log  *slog.Logger
	// Mailer sends account emails; nil disables them (emailEnabled=false).
	Mailer Mailer
	// PublicURL is the origin used in email links (no trailing slash).
	PublicURL string
	// Groq enables the AI analysis endpoints; nil disables them (503 ai_disabled).
	Groq *Groq
	// AIDailyLimit is the number of AI generations per user in a rolling 24 h (default 20).
	AIDailyLimit int
}

type Server struct {
	db   DB
	cfg  Config
	log  *slog.Logger
	mux  *http.ServeMux
	auth *limiter
	// clientErrs limits POST /api/client-errors per IP.
	clientErrs *limiter
	// aiInflight counts AI generations running per user, so concurrent requests cannot exceed the quota.
	aiMu       sync.Mutex
	aiInflight map[string]int
	// oauthRegs limits OAuth client registrations per IP; mcpCalls limits MCP requests per user.
	oauthRegs  *limiter
	mcpCalls   *limiter
	mcpHandler http.Handler
}

const cookieName = "forge_session"
const bodyLimit = 256 * 1024

// importBodyLimit applies to POST /api/account/import only.
const importBodyLimit = 20 << 20

// ForgeError is a domain or persistence rule violation with its HTTP status.
type ForgeError struct {
	Status  int
	Code    string
	Message string
	// Issue is a structured, localizable description of a validation problem.
	Issue *domain.Issue
}

func (e *ForgeError) Error() string { return e.Code + ": " + e.Message }

func fail(code, message string, status int) *ForgeError {
	return &ForgeError{Status: status, Code: code, Message: message}
}

func conflict(code, message string) *ForgeError { return fail(code, message, http.StatusConflict) }

func notFound(what string) *ForgeError {
	return fail("not_found", what+" not found", http.StatusNotFound)
}

func invalid(message string) *ForgeError {
	return fail("invalid_request", message, http.StatusBadRequest)
}

type user struct {
	ID            string `json:"id"`
	Email         string `json:"email"`
	EmailVerified bool   `json:"emailVerified"`
	IsCoach       bool   `json:"isCoach"`
}

type ctxKey struct{}

// request carries what a handler needs.
type request struct {
	*http.Request
	w    http.ResponseWriter
	user *user
}

func (r *request) param(name string) (string, error) {
	v := r.PathValue(name)
	if !isUUID(v) {
		return "", invalid("Invalid UUID: " + name)
	}
	return v, nil
}

// created wraps a response sent with 201.
type created struct{ v any }

// responded is returned by a handler that already wrote the whole response.
type responded struct{}

// noContent is a 204 response.
type noContent struct{}

type handler func(r *request) (any, error)

func New(db DB, cfg Config) *Server {
	if cfg.Log == nil {
		cfg.Log = slog.New(slog.DiscardHandler)
	}
	s := &Server{db: db, cfg: cfg, log: cfg.Log, mux: http.NewServeMux(), auth: newLimiter(10, time.Minute), clientErrs: newLimiter(30, time.Minute), aiInflight: map[string]int{},
		oauthRegs: newLimiter(20, time.Hour), mcpCalls: newLimiter(120, time.Minute)}
	s.mcpHandler = s.newMCPHandler()
	s.routes()
	return s
}

func (s *Server) handle(pattern string, h handler) {
	s.mux.HandleFunc(pattern, func(w http.ResponseWriter, req *http.Request) {
		r := &request{Request: req, w: w}
		if u, ok := req.Context().Value(ctxKey{}).(*user); ok {
			r.user = u
		}
		v, err := h(r)
		if err != nil {
			s.writeError(w, req, err)
			return
		}
		status := http.StatusOK
		switch c := v.(type) {
		case responded:
			return
		case noContent:
			w.WriteHeader(http.StatusNoContent)
			return
		case created:
			status, v = http.StatusCreated, c.v
		}
		writeJSON(w, status, v)
	})
}

func writeJSON(w http.ResponseWriter, status int, v any) {
	b, err := json.Marshal(v)
	if err != nil {
		status, b = http.StatusInternalServerError, []byte(`{"error":"internal","message":"Unexpected error"}`)
	}
	w.Header().Set("Content-Type", "application/json; charset=utf-8")
	w.WriteHeader(status)
	_, _ = w.Write(b)
}

type errorBody struct {
	Error   string        `json:"error"`
	Message string        `json:"message"`
	Issue   *domain.Issue `json:"issue,omitempty"`
}

func (s *Server) writeError(w http.ResponseWriter, req *http.Request, err error) {
	var fe *ForgeError
	var pe *pgconn.PgError
	switch {
	case errors.As(err, &fe):
		writeJSON(w, fe.Status, errorBody{Error: fe.Code, Message: fe.Message, Issue: fe.Issue})
	case errors.As(err, &pe) && pe.Code == "23505":
		// A client-chosen id collided: retrying the same change cannot succeed.
		writeJSON(w, http.StatusConflict, errorBody{Error: "id_conflict", Message: "Record already exists"})
	default:
		s.log.Error("request failed", "method", req.Method, "path", req.URL.Path, "err", err)
		writeJSON(w, http.StatusInternalServerError, errorBody{Error: "internal", Message: "Unexpected error"})
	}
}

// statusWriter records the status and size of a response for the access log.
type statusWriter struct {
	http.ResponseWriter
	status int
	bytes  int64
}

func (w *statusWriter) WriteHeader(code int) {
	if w.status == 0 {
		w.status = code
	}
	w.ResponseWriter.WriteHeader(code)
}

func (w *statusWriter) Write(b []byte) (int, error) {
	if w.status == 0 {
		w.status = http.StatusOK
	}
	n, err := w.ResponseWriter.Write(b)
	w.bytes += int64(n)
	return n, err
}

func (w *statusWriter) Unwrap() http.ResponseWriter { return w.ResponseWriter }

func (w *statusWriter) Flush() {
	if f, ok := w.ResponseWriter.(http.Flusher); ok {
		f.Flush()
	}
}

var saneRequestID = regexp.MustCompile(`^[A-Za-z0-9._-]{1,64}$`)

func requestID(req *http.Request) string {
	if id := req.Header.Get("X-Request-Id"); saneRequestID.MatchString(id) {
		return id
	}
	return randomHex(8)
}

// ServeHTTP logs the request, recovers from panics, applies the security
// headers, then routes /api/ or the PWA.
func (s *Server) ServeHTTP(rw http.ResponseWriter, req *http.Request) {
	start := time.Now()
	id := requestID(req)
	rw.Header().Set("X-Request-Id", id)
	w := &statusWriter{ResponseWriter: rw}
	var uid string
	defer func() {
		if p := recover(); p != nil {
			if p == http.ErrAbortHandler {
				panic(p)
			}
			s.log.Error("panic", "request_id", id, "method", req.Method, "path", req.URL.Path, "panic", fmt.Sprint(p), "stack", string(debug.Stack()))
			if w.status == 0 {
				writeJSON(w, http.StatusInternalServerError, errorBody{Error: "internal", Message: "Unexpected error"})
			}
		}
		s.logRequest(req, w, id, uid, time.Since(start))
	}()
	s.securityHeaders(w.Header())
	if isOAuthPath(req.URL.Path) {
		s.serveOAuth(w, req)
		return
	}
	if !strings.HasPrefix(req.URL.Path, "/api/") {
		s.serveWeb(w, req)
		return
	}
	w.Header().Add("Vary", "X-Forge-Athlete")
	if req.URL.Path == "/api/health" && (req.Method == http.MethodGet || req.Method == http.MethodHead) {
		s.health(w, req)
		return
	}
	if req.Method != http.MethodGet && req.Method != http.MethodHead {
		// Same-origin writes only; with SameSite=Lax this blocks CSRF.
		if origin := req.Header.Get("Origin"); origin != "" {
			u, err := url.Parse(origin)
			if err != nil || u.Host != req.Host {
				writeJSON(w, http.StatusForbidden, errorBody{Error: "bad_origin", Message: "Cross-origin request refused"})
				return
			}
		}
		limit := int64(bodyLimit)
		if req.URL.Path == "/api/account/import" {
			limit = importBodyLimit
		}
		req.Body = http.MaxBytesReader(w, req.Body, limit)
	}
	if c, err := req.Cookie(cookieName); err == nil && c.Value != "" {
		sess, err := resolveSession(req.Context(), s.db, c.Value)
		if err != nil {
			s.writeError(w, req, err)
			return
		}
		if sess == nil {
			s.clearCookie(w)
		} else {
			uid = sess.userID
			req = req.WithContext(context.WithValue(req.Context(), ctxKey{}, &user{ID: sess.userID, Email: sess.email, EmailVerified: sess.emailVerified, IsCoach: sess.isCoach}))
			if sess.renewedUntil != nil {
				s.setCookie(w, c.Value, *sess.renewedUntil)
			}
		}
	}
	s.mux.ServeHTTP(w, req)
}

// health pings the database: 200 when reachable, 503 otherwise.
func (s *Server) health(w http.ResponseWriter, req *http.Request) {
	ctx, cancel := context.WithTimeout(req.Context(), 2*time.Second)
	defer cancel()
	var one int
	if err := s.db.QueryRow(ctx, `select 1`).Scan(&one); err != nil {
		s.log.Error("health check failed", "err", err)
		writeJSON(w, http.StatusServiceUnavailable, errorBody{Error: "unavailable", Message: "Database unreachable"})
		return
	}
	writeJSON(w, http.StatusOK, map[string]bool{"ok": true})
}

func (s *Server) logRequest(req *http.Request, w *statusWriter, id, uid string, d time.Duration) {
	status := w.status
	if status == 0 {
		status = http.StatusOK
	}
	route := req.Pattern
	quiet := false
	switch {
	case !strings.HasPrefix(req.URL.Path, "/api/"):
		route, quiet = "web", true
	case req.URL.Path == "/api/health":
		route, quiet = "/api/health", true
	case route == "":
		route = "unmatched"
	}
	level := slog.LevelInfo
	switch {
	case status >= 500:
		level = slog.LevelError
	case quiet:
		level = slog.LevelDebug
	case status >= 400:
		level = slog.LevelWarn
	}
	attrs := []any{"method", req.Method, "route", route, "status", status,
		"duration_ms", float64(d.Microseconds()) / 1000, "bytes", w.bytes, "request_id", id}
	if uid != "" {
		attrs = append(attrs, "user_id", uid)
	}
	s.log.Log(req.Context(), level, "request", attrs...)
}

func (s *Server) securityHeaders(h http.Header) {
	csp := "default-src 'self';base-uri 'self';font-src 'self' https: data:;form-action 'self';frame-ancestors 'self';" +
		"img-src 'self' data:;object-src 'none';script-src 'self';script-src-attr 'none';style-src 'self' 'unsafe-inline';" +
		"connect-src 'self';worker-src 'self';manifest-src 'self'"
	if s.cfg.SecureCookies {
		csp += ";upgrade-insecure-requests"
	}
	h.Set("Content-Security-Policy", csp)
	h.Set("Cross-Origin-Opener-Policy", "same-origin")
	h.Set("Cross-Origin-Resource-Policy", "same-origin")
	h.Set("Origin-Agent-Cluster", "?1")
	h.Set("Referrer-Policy", "no-referrer")
	h.Set("Strict-Transport-Security", "max-age=31536000; includeSubDomains")
	h.Set("X-Content-Type-Options", "nosniff")
	h.Set("X-DNS-Prefetch-Control", "off")
	h.Set("X-Download-Options", "noopen")
	h.Set("X-Frame-Options", "SAMEORIGIN")
	h.Set("X-Permitted-Cross-Domain-Policies", "none")
	h.Set("X-XSS-Protection", "0")
}

func (s *Server) setCookie(w http.ResponseWriter, token string, expires time.Time) {
	http.SetCookie(w, &http.Cookie{Name: cookieName, Value: token, Path: "/", Expires: expires,
		HttpOnly: true, Secure: s.cfg.SecureCookies, SameSite: http.SameSiteLaxMode})
}

func (s *Server) clearCookie(w http.ResponseWriter) {
	http.SetCookie(w, &http.Cookie{Name: cookieName, Value: "", Path: "/", MaxAge: -1,
		Expires: time.Unix(0, 0), SameSite: http.SameSiteLaxMode})
}

// clientIP is the first X-Forwarded-For hop (the app runs behind a proxy), else the peer.
func (s *Server) clientIP(req *http.Request) string {
	if s.cfg.TrustProxy {
		if f := req.Header.Values("X-Forwarded-For"); len(f) > 0 {
			parts := strings.Split(f[len(f)-1], ",")
			if ip := strings.TrimSpace(parts[len(parts)-1]); ip != "" {
				return ip
			}
		}
	}
	host, _, err := net.SplitHostPort(req.RemoteAddr)
	if err != nil {
		return req.RemoteAddr
	}
	return host
}

// limiter is a fixed-window counter per key.
type limiter struct {
	mu     sync.Mutex
	max    int
	window time.Duration
	hits   map[string]*window
}

type window struct {
	start time.Time
	n     int
}

func newLimiter(max int, w time.Duration) *limiter {
	return &limiter{max: max, window: w, hits: map[string]*window{}}
}

func (l *limiter) allow(key string) bool {
	l.mu.Lock()
	defer l.mu.Unlock()
	t := time.Now()
	if len(l.hits) > 10000 {
		for k, w := range l.hits {
			if t.Sub(w.start) >= l.window {
				delete(l.hits, k)
			}
		}
	}
	w := l.hits[key]
	if w == nil || t.Sub(w.start) >= l.window {
		w = &window{start: t}
		l.hits[key] = w
	}
	w.n++
	return w.n <= l.max
}

func (s *Server) limited(h handler) handler {
	return func(r *request) (any, error) {
		if s.cfg.RateLimit && !s.auth.allow(r.URL.Path+"|"+s.clientIP(r.Request)) {
			return nil, fail("rate_limited", "Too many attempts, retry in 1 minute", http.StatusTooManyRequests)
		}
		return h(r)
	}
}

// body decodes the JSON request body into a generic object for validation.
func (r *request) body() (*fields, error) {
	ct := r.Header.Get("Content-Type")
	if ct != "" && !strings.HasPrefix(strings.ToLower(ct), "application/json") {
		return nil, fail("unsupported_media_type", "Expected application/json", http.StatusUnsupportedMediaType)
	}
	raw, err := io.ReadAll(r.Body)
	if err != nil {
		var mb *http.MaxBytesError
		if errors.As(err, &mb) {
			return nil, fail("request_error", "Request body is too large", http.StatusRequestEntityTooLarge)
		}
		return nil, invalid("Unreadable body")
	}
	if len(strings.TrimSpace(string(raw))) == 0 {
		raw = []byte("{}")
	}
	return parseFields(raw)
}
