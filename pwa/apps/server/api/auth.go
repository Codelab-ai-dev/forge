package api

import (
	"context"
	"crypto/rand"
	"crypto/sha256"
	"crypto/subtle"
	"encoding/base64"
	"encoding/hex"
	"errors"
	"strconv"
	"strings"
	"sync"
	"time"

	"github.com/jackc/pgx/v5"
	"golang.org/x/crypto/scrypt"
)

// OWASP-recommended scrypt cost (N=2^17, r=8, p=1): 128 MiB per hash.
const (
	scryptN, scryptR, scryptP = 131072, 8, 1
	keyLen                    = 64
	maxScryptN                = 1 << 20
)

// Hashing is memory hungry; a couple at a time keeps the container small.
var scryptSlots = make(chan struct{}, 2)

var b64 = base64.RawURLEncoding

func scryptKey(ctx context.Context, password string, salt []byte, n, r, p, length int) ([]byte, error) {
	select {
	case scryptSlots <- struct{}{}:
	case <-ctx.Done():
		return nil, ctx.Err()
	}
	defer func() { <-scryptSlots }()
	return scrypt.Key([]byte(password), salt, n, r, p, length)
}

// hashPassword returns `scrypt$N$r$p$salt$hash` with base64url parts.
func hashPassword(ctx context.Context, password string) (string, error) {
	salt := make([]byte, 16)
	_, _ = rand.Read(salt)
	key, err := scryptKey(ctx, password, salt, scryptN, scryptR, scryptP, keyLen)
	if err != nil {
		return "", err
	}
	return strings.Join([]string{"scrypt", strconv.Itoa(scryptN), strconv.Itoa(scryptR), strconv.Itoa(scryptP),
		b64.EncodeToString(salt), b64.EncodeToString(key)}, "$"), nil
}

func verifyPassword(ctx context.Context, password, stored string) (bool, error) {
	parts := strings.Split(stored, "$")
	if len(parts) != 6 || parts[0] != "scrypt" {
		return false, nil
	}
	n, err1 := strconv.Atoi(parts[1])
	r, err2 := strconv.Atoi(parts[2])
	p, err3 := strconv.Atoi(parts[3])
	salt, err4 := b64.DecodeString(parts[4])
	expected, err5 := b64.DecodeString(parts[5])
	if errors.Join(err1, err2, err3, err4, err5) != nil || n > maxScryptN || r > 32 || p > 16 || len(expected) == 0 {
		return false, nil
	}
	key, err := scryptKey(ctx, password, salt, n, r, p, len(expected))
	if err != nil {
		return false, err
	}
	return subtle.ConstantTimeCompare(key, expected) == 1, nil
}

// Hash checked for unknown emails, so timing does not reveal which accounts exist.
var dummyHash = sync.OnceValues(func() (string, error) {
	return hashPassword(context.Background(), "not-a-real-password")
})

const (
	sessionTTL = 60 * 24 * time.Hour
	renewBelow = 30 * 24 * time.Hour
)

func tokenHash(token string) string {
	h := sha256.Sum256([]byte(token))
	return hex.EncodeToString(h[:])
}

func createSession(ctx context.Context, db DB, userID string) (string, time.Time, error) {
	buf := make([]byte, 32)
	_, _ = rand.Read(buf)
	token := b64.EncodeToString(buf)
	expires := now().Add(sessionTTL)
	_, err := db.Exec(ctx, `insert into auth_sessions (token_hash, user_id, expires_at) values ($1, $2, $3)`,
		tokenHash(token), userID, expires)
	return token, expires, err
}

type session struct {
	userID, email          string
	emailVerified, isCoach bool
	renewedUntil           *time.Time
}

// resolveSession returns the user of a valid token, extending sessions close to expiry.
func resolveSession(ctx context.Context, db DB, token string) (*session, error) {
	h := tokenHash(token)
	var s session
	var expires time.Time
	err := db.QueryRow(ctx, `select s.user_id, s.expires_at, u.email, u.email_verified_at is not null, u.is_coach
		from auth_sessions s join users u on u.id = s.user_id
		where s.token_hash = $1 and s.expires_at > now()`, h).
		Scan(&s.userID, &expires, &s.email, &s.emailVerified, &s.isCoach)
	if errors.Is(err, pgx.ErrNoRows) {
		return nil, nil
	}
	if err != nil {
		return nil, err
	}
	if time.Until(expires) < renewBelow {
		until := now().Add(sessionTTL)
		if _, err := db.Exec(ctx, `update auth_sessions set expires_at = $1 where token_hash = $2`, until, h); err != nil {
			return nil, err
		}
		s.renewedUntil = &until
	}
	return &s, nil
}

func PurgeExpiredSessions(ctx context.Context, db DB) error {
	_, err := db.Exec(ctx, `delete from auth_sessions where expires_at < now()`)
	return err
}

// ── Routes ──────────────────────────────────────────────────────────────────

type meResponse struct {
	User    user        `json:"user"`
	Athlete *athleteDto `json:"athlete"`
}

func (r *request) authed() (*user, error) {
	if r.user == nil {
		return nil, fail("unauthorized", "Sign in required", 401)
	}
	return r.user, nil
}

func credentials(f *fields, minPassword int) (email, password string) {
	email = strings.ToLower(strings.TrimSpace(f.str("email", 0, 0)))
	if len(*f.errs) == 0 && (!validEmail(email) || len(email) > 254) {
		f.fail("email", "Invalid email address")
	}
	password = f.str("password", minPassword, 200)
	return
}

func (s *Server) register(r *request) (any, error) {
	if !s.cfg.AllowRegistration {
		return nil, fail("registration_closed", "Registration is closed", 403)
	}
	f, err := r.body()
	if err != nil {
		return nil, err
	}
	email, password := credentials(f, 10)
	locale := localeOf(f)
	if err := f.done(); err != nil {
		return nil, err
	}
	hash, err := hashPassword(r.Context(), password)
	if err != nil {
		return nil, err
	}
	var id string
	err = s.db.QueryRow(r.Context(), `insert into users (id, email, password_hash) values ($1, $2, $3)
		on conflict do nothing returning id`, newID(), email, hash).Scan(&id)
	if errors.Is(err, pgx.ErrNoRows) {
		return nil, conflict("email_taken", "An account with this email already exists")
	}
	if err != nil {
		return nil, err
	}
	token, expires, err := createSession(r.Context(), s.db, id)
	if err != nil {
		return nil, err
	}
	s.setCookie(r.w, token, expires)
	if s.cfg.Mailer != nil {
		go s.mailVerification(id, email, locale)
	}
	return created{meResponse{User: user{ID: id, Email: email}}}, nil
}

// mailVerification sends the verification email after registration; failures are only logged.
func (s *Server) mailVerification(userID, email, locale string) {
	ctx, cancel := context.WithTimeout(context.Background(), 40*time.Second)
	defer cancel()
	if err := s.sendVerificationMail(ctx, userID, email, locale); err != nil {
		s.log.Error("send verification failed", "user_id", userID, "err", err)
	}
}

func (s *Server) login(r *request) (any, error) {
	f, err := r.body()
	if err != nil {
		return nil, err
	}
	email, password := credentials(f, 1)
	if err := f.done(); err != nil {
		return nil, err
	}
	var id, hash string
	var verified, isCoach bool
	err = s.db.QueryRow(r.Context(), `select id, password_hash, email_verified_at is not null, is_coach from users where email = $1`, email).
		Scan(&id, &hash, &verified, &isCoach)
	found := err == nil
	if err != nil && !errors.Is(err, pgx.ErrNoRows) {
		return nil, err
	}
	if !found {
		if hash, err = dummyHash(); err != nil {
			return nil, err
		}
	}
	ok, err := verifyPassword(r.Context(), password, hash)
	if err != nil {
		return nil, err
	}
	if !found || !ok {
		return nil, fail("invalid_credentials", "Wrong email or password", 401)
	}
	token, expires, err := createSession(r.Context(), s.db, id)
	if err != nil {
		return nil, err
	}
	s.setCookie(r.w, token, expires)
	a, err := athleteForUser(r.Context(), s.db, id)
	if err != nil {
		return nil, err
	}
	return meResponse{User: user{ID: id, Email: email, EmailVerified: verified, IsCoach: isCoach}, Athlete: a}, nil
}

func (s *Server) logout(r *request) (any, error) {
	if c, err := r.Cookie(cookieName); err == nil && c.Value != "" {
		if _, err := s.db.Exec(r.Context(), `delete from auth_sessions where token_hash = $1`, tokenHash(c.Value)); err != nil {
			return nil, err
		}
	}
	s.clearCookie(r.w)
	return map[string]bool{"ok": true}, nil
}

func (s *Server) me(r *request) (any, error) {
	u, err := r.authed()
	if err != nil {
		return nil, err
	}
	// A coach reading as a linked athlete gets that athlete's profile (units,
	// name) next to their own user.
	var a *athleteDto
	if h := r.Header.Get("X-Forge-Athlete"); h != "" {
		a, err = r.readAs(s.db, u, h)
	} else {
		a, err = athleteForUser(r.Context(), s.db, u.ID)
	}
	if err != nil {
		return nil, err
	}
	return meResponse{User: *u, Athlete: a}, nil
}
