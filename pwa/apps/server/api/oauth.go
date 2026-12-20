package api

// OAuth 2.1 authorization server for the MCP endpoint (mcp.go), so assistants
// such as Claude, ChatGPT or Gemini can connect on behalf of a user:
//
//   - RFC 9728 protected resource metadata and RFC 8414 server metadata
//   - RFC 7591 dynamic client registration (public clients, no secret)
//   - authorization code with PKCE S256 only; the user approves in the web app
//     (/oauth/authorize), which calls POST /api/oauth/authorize
//   - rotating refresh tokens and RFC 7009 revocation
//
// Personal keys (POST /api/mcp/keys) are long-lived bearer tokens for clients
// that only take a header. Every token belongs to a grant ("connection") the
// user can list and revoke; tokens are stored as sha256 hashes.

import (
	"context"
	"crypto/rand"
	"crypto/sha256"
	"encoding/base64"
	"encoding/json"
	"errors"
	"net"
	"net/http"
	"net/url"
	"slices"
	"strings"
	"time"

	"github.com/jackc/pgx/v5"
)

const (
	scopeRead   = "forge.read"
	scopeDrafts = "forge.drafts"

	accessTTL  = time.Hour
	refreshTTL = 60 * 24 * time.Hour
	codeTTL    = 5 * time.Minute

	maxPersonalKeys = 10
	maxRedirectURIs = 10
)

var allScopes = []string{scopeRead, scopeDrafts}

// origin is the public origin used in metadata and links: PUBLIC_URL, else the request's.
func (s *Server) origin(req *http.Request) string {
	if s.cfg.PublicURL != "" {
		return s.cfg.PublicURL
	}
	scheme := "http"
	if req.TLS != nil || s.cfg.SecureCookies {
		scheme = "https"
	}
	if p := req.Header.Get("X-Forwarded-Proto"); s.cfg.TrustProxy && (p == "http" || p == "https") {
		scheme = p
	}
	return scheme + "://" + req.Host
}

func (s *Server) resourceURL(req *http.Request) string { return s.origin(req) + "/mcp" }

func (s *Server) resourceMetadataURL(req *http.Request) string {
	return s.origin(req) + "/.well-known/oauth-protected-resource/mcp"
}

// isOAuthPath reports the paths served by serveOAuth (outside /api/, with CORS and no cookies).
func isOAuthPath(p string) bool {
	return p == "/mcp" || p == "/oauth/token" || p == "/oauth/register" || p == "/oauth/revoke" ||
		strings.HasPrefix(p, "/.well-known/oauth-")
}

// serveOAuth answers the MCP endpoint and the OAuth endpoints called by assistants.
// They are cross-origin and authenticated by bearer tokens or PKCE, never by cookies.
func (s *Server) serveOAuth(w http.ResponseWriter, req *http.Request) {
	h := w.Header()
	h.Set("Access-Control-Allow-Origin", "*")
	h.Set("Access-Control-Allow-Methods", "GET, POST, DELETE, OPTIONS")
	h.Set("Access-Control-Allow-Headers", "Authorization, Content-Type, Accept, Mcp-Session-Id, Mcp-Protocol-Version, Last-Event-ID")
	h.Set("Access-Control-Expose-Headers", "WWW-Authenticate, Mcp-Session-Id")
	h.Set("Cross-Origin-Resource-Policy", "cross-origin")
	if req.Method == http.MethodOptions {
		h.Set("Access-Control-Max-Age", "600")
		w.WriteHeader(http.StatusNoContent)
		return
	}
	req.Body = http.MaxBytesReader(w, req.Body, bodyLimit)
	p := req.URL.Path
	switch {
	case p == "/mcp":
		s.serveMCP(w, req)
	case strings.HasPrefix(p, "/.well-known/oauth-protected-resource"):
		s.onlyGet(w, req, func() any {
			return map[string]any{
				"resource":                 s.resourceURL(req),
				"authorization_servers":    []string{s.origin(req)},
				"scopes_supported":         allScopes,
				"bearer_methods_supported": []string{"header"},
				"resource_name":            "FORGE",
			}
		})
	case p == "/.well-known/oauth-authorization-server" || p == "/.well-known/oauth-authorization-server/mcp":
		s.onlyGet(w, req, func() any {
			o := s.origin(req)
			return map[string]any{
				"issuer":                                     o,
				"authorization_endpoint":                     o + "/oauth/authorize",
				"token_endpoint":                             o + "/oauth/token",
				"registration_endpoint":                      o + "/oauth/register",
				"revocation_endpoint":                        o + "/oauth/revoke",
				"scopes_supported":                           allScopes,
				"response_types_supported":                   []string{"code"},
				"grant_types_supported":                      []string{"authorization_code", "refresh_token"},
				"code_challenge_methods_supported":           []string{"S256"},
				"token_endpoint_auth_methods_supported":      []string{"none"},
				"revocation_endpoint_auth_methods_supported": []string{"none"},
				"client_id_metadata_document_supported":      false,
			}
		})
	case p == "/oauth/register" && req.Method == http.MethodPost:
		s.oauthRegister(w, req)
	case p == "/oauth/token" && req.Method == http.MethodPost:
		s.oauthToken(w, req)
	case p == "/oauth/revoke" && req.Method == http.MethodPost:
		s.oauthRevoke(w, req)
	default:
		writeJSON(w, http.StatusNotFound, errorBody{Error: "not_found", Message: "Not found"})
	}
}

func (s *Server) onlyGet(w http.ResponseWriter, req *http.Request, body func() any) {
	if req.Method != http.MethodGet && req.Method != http.MethodHead {
		writeJSON(w, http.StatusMethodNotAllowed, errorBody{Error: "method_not_allowed", Message: "Use GET"})
		return
	}
	w.Header().Set("Cache-Control", "public, max-age=300")
	writeJSON(w, http.StatusOK, body())
}

// oauthError is the RFC 6749 §5.2 error body.
func oauthError(w http.ResponseWriter, status int, code, description string) {
	w.Header().Set("Cache-Control", "no-store")
	writeJSON(w, status, map[string]string{"error": code, "error_description": description})
}

func randomToken(prefix string) string {
	buf := make([]byte, 32)
	_, _ = rand.Read(buf)
	return prefix + base64.RawURLEncoding.EncodeToString(buf)
}

// ── Client registration (RFC 7591) ─────────────────────────────────────────

func (s *Server) oauthRegister(w http.ResponseWriter, req *http.Request) {
	if s.cfg.RateLimit && !s.oauthRegs.allow(s.clientIP(req)) {
		oauthError(w, http.StatusTooManyRequests, "slow_down", "Too many registrations, try again later.")
		return
	}
	var body struct {
		ClientName   string   `json:"client_name"`
		RedirectURIs []string `json:"redirect_uris"`
		GrantTypes   []string `json:"grant_types"`
	}
	if err := json.NewDecoder(req.Body).Decode(&body); err != nil {
		oauthError(w, http.StatusBadRequest, "invalid_client_metadata", "The body must be a JSON object.")
		return
	}
	if len(body.RedirectURIs) == 0 || len(body.RedirectURIs) > maxRedirectURIs {
		oauthError(w, http.StatusBadRequest, "invalid_redirect_uri", "Send between 1 and 10 redirect_uris.")
		return
	}
	for _, u := range body.RedirectURIs {
		if !validRedirectURI(u) {
			oauthError(w, http.StatusBadRequest, "invalid_redirect_uri", "Redirect URIs must be https, a loopback http address or an app scheme: "+cutText(u, 200))
			return
		}
	}
	for _, g := range body.GrantTypes {
		if g != "authorization_code" && g != "refresh_token" {
			oauthError(w, http.StatusBadRequest, "invalid_client_metadata", "Unsupported grant type: "+cutText(g, 50))
			return
		}
	}
	name := cutText(strings.TrimSpace(body.ClientName), 100)
	if name == "" {
		name = "MCP client"
	}
	id := randomToken("fc_")
	issued := now()
	if _, err := s.db.Exec(req.Context(), `insert into oauth_clients (id, name, redirect_uris, created_at) values ($1, $2, $3, $4)`,
		id, name, body.RedirectURIs, issued); err != nil {
		s.writeError(w, req, err)
		return
	}
	w.Header().Set("Cache-Control", "no-store")
	writeJSON(w, http.StatusCreated, map[string]any{
		"client_id":                  id,
		"client_id_issued_at":        issued.Unix(),
		"client_name":                name,
		"redirect_uris":              body.RedirectURIs,
		"grant_types":                []string{"authorization_code", "refresh_token"},
		"response_types":             []string{"code"},
		"token_endpoint_auth_method": "none",
	})
}

func isLoopback(host string) bool {
	if host == "localhost" {
		return true
	}
	ip := net.ParseIP(host)
	return ip != nil && ip.IsLoopback()
}

// validRedirectURI accepts https, http on a loopback address (RFC 8252) and
// private-use app schemes such as cursor://; never script-capable schemes.
func validRedirectURI(raw string) bool {
	u, err := url.Parse(raw)
	if err != nil || len(raw) > 500 || u.Fragment != "" || u.Scheme == "" {
		return false
	}
	switch strings.ToLower(u.Scheme) {
	case "https":
		return u.Host != ""
	case "http":
		return isLoopback(u.Hostname())
	case "javascript", "data", "file", "vbscript", "blob", "about", "ftp", "ws", "wss":
		return false
	default:
		return true
	}
}

// redirectAllowed matches a redirect URI against the registered ones. Loopback
// URIs may use any port, as native apps pick a free one (RFC 8252 §7.3).
func redirectAllowed(registered []string, raw string) bool {
	if slices.Contains(registered, raw) {
		return true
	}
	u, err := url.Parse(raw)
	if err != nil || u.Scheme != "http" || !isLoopback(u.Hostname()) {
		return false
	}
	for _, r := range registered {
		v, err := url.Parse(r)
		if err == nil && v.Scheme == "http" && v.Hostname() == u.Hostname() && v.Path == u.Path && v.RawQuery == u.RawQuery {
			return true
		}
	}
	return false
}

// ── Authorization (approved in the web app) ────────────────────────────────

type authorizeParams struct {
	ClientID            string `json:"clientId"`
	RedirectURI         string `json:"redirectUri"`
	ResponseType        string `json:"responseType"`
	CodeChallenge       string `json:"codeChallenge"`
	CodeChallengeMethod string `json:"codeChallengeMethod"`
	Scope               string `json:"scope"`
	State               string `json:"state"`
	Resource            string `json:"resource"`
}

type oauthClient struct {
	ID           string
	Name         string
	RedirectURIs []string
}

func loadClient(ctx context.Context, db DB, id string) (*oauthClient, error) {
	var c oauthClient
	err := db.QueryRow(ctx, `select id, name, redirect_uris from oauth_clients where id = $1`, id).Scan(&c.ID, &c.Name, &c.RedirectURIs)
	if errors.Is(err, pgx.ErrNoRows) {
		return nil, nil
	}
	return &c, err
}

// grantedScopes keeps the known scopes asked for; none known means all of them.
func grantedScopes(scope string) []string {
	var out []string
	for _, s := range strings.Fields(scope) {
		if slices.Contains(allScopes, s) && !slices.Contains(out, s) {
			out = append(out, s)
		}
	}
	if len(out) == 0 {
		return slices.Clone(allScopes)
	}
	if !slices.Contains(out, scopeRead) {
		out = append([]string{scopeRead}, out...)
	}
	return out
}

// checkAuthorize validates the request. Errors about the client or the redirect
// URI are shown to the user (never redirected); the rest go back to the client.
func (s *Server) checkAuthorize(r *request, p authorizeParams) (*oauthClient, string, error) {
	if p.ClientID == "" || p.RedirectURI == "" {
		return nil, "", invalid("client_id and redirect_uri are required")
	}
	c, err := loadClient(r.Context(), s.db, p.ClientID)
	if err != nil {
		return nil, "", err
	}
	if c == nil {
		return nil, "", fail("unknown_client", "This application is not registered. Connect it again from the assistant.", http.StatusBadRequest)
	}
	if !redirectAllowed(c.RedirectURIs, p.RedirectURI) {
		return nil, "", fail("bad_redirect", "The return address does not belong to this application.", http.StatusBadRequest)
	}
	switch {
	case p.ResponseType != "code":
		return c, "unsupported_response_type", nil
	case p.CodeChallengeMethod != "S256" || len(p.CodeChallenge) < 43 || len(p.CodeChallenge) > 128:
		return c, "invalid_request", nil
	case p.Resource != "" && strings.TrimRight(p.Resource, "/") != s.resourceURL(r.Request):
		return c, "invalid_target", nil
	}
	return c, "", nil
}

func withQuery(raw string, values map[string]string) string {
	u, _ := url.Parse(raw)
	q := u.Query()
	for k, v := range values {
		if v != "" {
			q.Set(k, v)
		}
	}
	u.RawQuery = q.Encode()
	return u.String()
}

func authorizeQuery(r *request) authorizeParams {
	q := r.URL.Query()
	return authorizeParams{ClientID: q.Get("client_id"), RedirectURI: q.Get("redirect_uri"), ResponseType: q.Get("response_type"),
		CodeChallenge: q.Get("code_challenge"), CodeChallengeMethod: q.Get("code_challenge_method"), Scope: q.Get("scope"),
		State: q.Get("state"), Resource: q.Get("resource")}
}

// GET /api/oauth/authorize?<authorization request>: what the consent screen shows.
func (s *Server) describeAuthorize(r *request) (any, error) {
	p := authorizeQuery(r)
	c, oauthErr, err := s.checkAuthorize(r, p)
	if err != nil {
		return nil, err
	}
	u, _ := url.Parse(p.RedirectURI)
	out := map[string]any{"clientName": c.Name, "redirectHost": u.Scheme + "://" + u.Host, "scopes": grantedScopes(p.Scope)}
	if oauthErr != "" {
		out["errorRedirect"] = withQuery(p.RedirectURI, map[string]string{"error": oauthErr, "state": p.State, "iss": s.origin(r.Request)})
	}
	return out, nil
}

// POST /api/oauth/authorize {…params, approve}: the signed-in user's answer.
func (s *Server) answerAuthorize(r *request) (any, error) {
	u, err := r.authed()
	if err != nil {
		return nil, err
	}
	var body struct {
		authorizeParams
		Approve bool `json:"approve"`
	}
	if err := json.NewDecoder(r.Body).Decode(&body); err != nil {
		return nil, invalid("Expected a JSON object")
	}
	p := body.authorizeParams
	c, oauthErr, err := s.checkAuthorize(r, p)
	if err != nil {
		return nil, err
	}
	iss := s.origin(r.Request)
	if oauthErr != "" {
		return map[string]string{"redirectTo": withQuery(p.RedirectURI, map[string]string{"error": oauthErr, "state": p.State, "iss": iss})}, nil
	}
	if !body.Approve {
		return map[string]string{"redirectTo": withQuery(p.RedirectURI, map[string]string{"error": "access_denied", "state": p.State, "iss": iss})}, nil
	}
	code := randomToken("")
	ctx := r.Context()
	_, _ = s.db.Exec(ctx, `delete from oauth_codes where expires_at < now()`)
	if _, err := s.db.Exec(ctx, `insert into oauth_codes (code_hash, client_id, user_id, redirect_uri, code_challenge, scopes, expires_at)
		values ($1, $2, $3, $4, $5, $6, $7)`, tokenHash(code), c.ID, u.ID, p.RedirectURI, p.CodeChallenge, grantedScopes(p.Scope), now().Add(codeTTL)); err != nil {
		return nil, err
	}
	return map[string]string{"redirectTo": withQuery(p.RedirectURI, map[string]string{"code": code, "state": p.State, "iss": iss})}, nil
}

// ── Tokens ─────────────────────────────────────────────────────────────────

type tokenPair struct {
	AccessToken  string `json:"access_token"`
	TokenType    string `json:"token_type"`
	ExpiresIn    int    `json:"expires_in"`
	RefreshToken string `json:"refresh_token"`
	Scope        string `json:"scope"`
}

func issueTokens(ctx context.Context, db DB, grantID string, scopes []string) (tokenPair, error) {
	access, refresh := randomToken("forge_at_"), randomToken("forge_rt_")
	t := now()
	if _, err := db.Exec(ctx, `insert into mcp_tokens (token_hash, grant_id, kind, expires_at) values ($1, $3, 'access', $4), ($2, $3, 'refresh', $5)`,
		tokenHash(access), tokenHash(refresh), grantID, t.Add(accessTTL), t.Add(refreshTTL)); err != nil {
		return tokenPair{}, err
	}
	return tokenPair{AccessToken: access, TokenType: "Bearer", ExpiresIn: int(accessTTL.Seconds()), RefreshToken: refresh, Scope: strings.Join(scopes, " ")}, nil
}

func pkceMatches(verifier, challenge string) bool {
	if len(verifier) < 43 || len(verifier) > 128 {
		return false
	}
	sum := sha256.Sum256([]byte(verifier))
	return base64.RawURLEncoding.EncodeToString(sum[:]) == challenge
}

var errGrant = errors.New("invalid_grant")

func (s *Server) oauthToken(w http.ResponseWriter, req *http.Request) {
	if err := req.ParseForm(); err != nil {
		oauthError(w, http.StatusBadRequest, "invalid_request", "Send an application/x-www-form-urlencoded body.")
		return
	}
	f := req.PostForm
	if res := f.Get("resource"); res != "" && strings.TrimRight(res, "/") != s.resourceURL(req) {
		oauthError(w, http.StatusBadRequest, "invalid_target", "Unknown resource.")
		return
	}
	ctx := req.Context()
	var pair tokenPair
	var err error
	switch f.Get("grant_type") {
	case "authorization_code":
		// The code is spent by the first attempt, right or wrong.
		var clientID, userID, redirect, challenge string
		var scopes []string
		err = s.db.QueryRow(ctx, `delete from oauth_codes where code_hash = $1 and expires_at > now()
			returning client_id, user_id, redirect_uri, code_challenge, scopes`, tokenHash(f.Get("code"))).
			Scan(&clientID, &userID, &redirect, &challenge, &scopes)
		if errors.Is(err, pgx.ErrNoRows) || err == nil && (clientID != f.Get("client_id") || redirect != f.Get("redirect_uri") ||
			!pkceMatches(f.Get("code_verifier"), challenge)) {
			err = errGrant
		}
		if err != nil {
			break
		}
		pair, err = inTx(ctx, s.db, func(tx DB) (tokenPair, error) {
			var name string
			if err := tx.QueryRow(ctx, `select name from oauth_clients where id = $1`, clientID).Scan(&name); err != nil {
				return tokenPair{}, err
			}
			grantID := newID()
			if _, err := tx.Exec(ctx, `insert into mcp_grants (id, user_id, client_id, name, scopes, last_used_at) values ($1, $2, $3, $4, $5, now())`,
				grantID, userID, clientID, name, scopes); err != nil {
				return tokenPair{}, err
			}
			return issueTokens(ctx, tx, grantID, scopes)
		})
	case "refresh_token":
		pair, err = inTx(ctx, s.db, func(tx DB) (tokenPair, error) {
			var grantID, clientID string
			var scopes []string
			err := tx.QueryRow(ctx, `delete from mcp_tokens t using mcp_grants g where t.token_hash = $1 and t.kind = 'refresh'
				and t.expires_at > now() and g.id = t.grant_id returning g.id, coalesce(g.client_id, ''), g.scopes`, tokenHash(f.Get("refresh_token"))).
				Scan(&grantID, &clientID, &scopes)
			if errors.Is(err, pgx.ErrNoRows) {
				return tokenPair{}, errGrant
			}
			if err != nil {
				return tokenPair{}, err
			}
			if id := f.Get("client_id"); id != "" && id != clientID {
				return tokenPair{}, errGrant
			}
			_, _ = tx.Exec(ctx, `delete from mcp_tokens where grant_id = $1 and expires_at < now()`, grantID)
			return issueTokens(ctx, tx, grantID, scopes)
		})
	default:
		oauthError(w, http.StatusBadRequest, "unsupported_grant_type", "Use authorization_code or refresh_token.")
		return
	}
	if errors.Is(err, errGrant) {
		oauthError(w, http.StatusBadRequest, "invalid_grant", "The code or refresh token is invalid, expired or already used.")
		return
	}
	if err != nil {
		s.writeError(w, req, err)
		return
	}
	w.Header().Set("Cache-Control", "no-store")
	w.Header().Set("Pragma", "no-cache")
	writeJSON(w, http.StatusOK, pair)
}

// oauthRevoke ends the whole connection a token belongs to (RFC 7009: always 200).
func (s *Server) oauthRevoke(w http.ResponseWriter, req *http.Request) {
	if err := req.ParseForm(); err != nil {
		oauthError(w, http.StatusBadRequest, "invalid_request", "Send an application/x-www-form-urlencoded body.")
		return
	}
	if t := req.PostForm.Get("token"); t != "" {
		if _, err := s.db.Exec(req.Context(), `delete from mcp_grants where id = (select grant_id from mcp_tokens where token_hash = $1)`, tokenHash(t)); err != nil {
			s.writeError(w, req, err)
			return
		}
	}
	w.WriteHeader(http.StatusOK)
}

// bearerUser resolves an MCP bearer token (access token or personal key).
type bearer struct {
	UserID  string
	GrantID string
	Scopes  []string
	Expires time.Time
}

func (s *Server) resolveBearer(ctx context.Context, token string) (*bearer, error) {
	var b bearer
	var expires *time.Time
	var used *time.Time
	err := s.db.QueryRow(ctx, `select g.user_id, g.id, g.scopes, t.expires_at, g.last_used_at from mcp_tokens t join mcp_grants g on g.id = t.grant_id
		where t.token_hash = $1 and t.kind in ('access', 'personal') and (t.expires_at is null or t.expires_at > now())`, tokenHash(token)).
		Scan(&b.UserID, &b.GrantID, &b.Scopes, &expires, &used)
	if errors.Is(err, pgx.ErrNoRows) {
		return nil, nil
	}
	if err != nil {
		return nil, err
	}
	b.Expires = now().Add(accessTTL)
	if expires != nil {
		b.Expires = *expires
	}
	if used == nil || now().Sub(*used) > time.Minute {
		_, _ = s.db.Exec(ctx, `update mcp_grants set last_used_at = now() where id = $1`, b.GrantID)
	}
	return &b, nil
}

// ── Connections managed from the web app ───────────────────────────────────

type connectionDto struct {
	ID         string     `json:"id"`
	Name       string     `json:"name"`
	Kind       string     `json:"kind"`
	Scopes     []string   `json:"scopes"`
	CreatedAt  time.Time  `json:"createdAt"`
	LastUsedAt *time.Time `json:"lastUsedAt"`
}

const connectionColumns = `id, name, case when client_id is null then 'key' else 'oauth' end, scopes, created_at, last_used_at`

func scanConnection(row pgx.Row) (connectionDto, error) {
	var c connectionDto
	return c, row.Scan(&c.ID, &c.Name, &c.Kind, &c.Scopes, &c.CreatedAt, &c.LastUsedAt)
}

func (s *Server) listConnections(r *request) (any, error) {
	u, err := r.authed()
	if err != nil {
		return nil, err
	}
	// OAuth connections whose refresh token expired are gone for good.
	_, _ = s.db.Exec(r.Context(), `delete from mcp_grants g where g.user_id = $1 and g.client_id is not null
		and not exists (select 1 from mcp_tokens t where t.grant_id = g.id and t.expires_at > now())`, u.ID)
	rows, err := s.db.Query(r.Context(), `select `+connectionColumns+` from mcp_grants where user_id = $1 order by created_at desc`, u.ID)
	out, err := collect(rows, err, scanConnection)
	if out == nil && err == nil {
		out = []connectionDto{}
	}
	return out, err
}

func (s *Server) createKey(r *request) (any, error) {
	u, err := r.authed()
	if err != nil {
		return nil, err
	}
	f, err := r.body()
	if err != nil {
		return nil, err
	}
	name := f.str("name", 1, 60)
	if err := f.done(); err != nil {
		return nil, err
	}
	ctx := r.Context()
	type out struct {
		Connection connectionDto `json:"connection"`
		Token      string        `json:"token"`
	}
	res, err := inTx(ctx, s.db, func(tx DB) (out, error) {
		var n int
		if err := tx.QueryRow(ctx, `select count(*) from mcp_grants where user_id = $1 and client_id is null`, u.ID).Scan(&n); err != nil {
			return out{}, err
		}
		if n >= maxPersonalKeys {
			return out{}, conflict("too_many_keys", "Delete a key before creating another (at most 10).")
		}
		id, token := newID(), randomToken("forge_pat_")
		if _, err := tx.Exec(ctx, `insert into mcp_grants (id, user_id, name, scopes) values ($1, $2, $3, $4)`, id, u.ID, name, allScopes); err != nil {
			return out{}, err
		}
		if _, err := tx.Exec(ctx, `insert into mcp_tokens (token_hash, grant_id, kind) values ($1, $2, 'personal')`, tokenHash(token), id); err != nil {
			return out{}, err
		}
		c, err := scanConnection(tx.QueryRow(ctx, `select `+connectionColumns+` from mcp_grants where id = $1`, id))
		return out{c, token}, err
	})
	if err != nil {
		return nil, err
	}
	return created{res}, nil
}

func (s *Server) deleteConnection(r *request) (any, error) {
	u, err := r.authed()
	if err != nil {
		return nil, err
	}
	id, err := r.param("id")
	if err != nil {
		return nil, err
	}
	tag, err := s.db.Exec(r.Context(), `delete from mcp_grants where id = $1 and user_id = $2`, id, u.ID)
	if err != nil {
		return nil, err
	}
	if tag.RowsAffected() == 0 {
		return nil, notFound("Connection")
	}
	return map[string]bool{"ok": true}, nil
}
