package api

import (
	"bytes"
	"context"
	"crypto/ecdsa"
	"crypto/elliptic"
	"crypto/rand"
	"encoding/json"
	"fmt"
	"io"
	"log/slog"
	"net/http"
	"net/url"
	"strings"
	"sync"
	"time"

	"github.com/jackc/pgx/v5"
)

// PushConfig configures Web Push. Subject empty disables it.
type PushConfig struct {
	// Subject is the VAPID contact: a mailto: or https: URI (RFC 8292 section 2.1).
	Subject string
	// PrivateKey optionally overrides the stored key: base64url of the raw 32-byte scalar.
	PrivateKey string
	// AllowInsecureEndpoints accepts http:// push endpoints. Tests only.
	AllowInsecureEndpoints bool
}

// Push sends Web Push messages signed with the server's VAPID key.
type Push struct {
	key      *ecdsa.PrivateKey
	public   string
	subject  string
	insecure bool
	client   *http.Client
	log      *slog.Logger
	// now is the clock of the scheduler (injectable for tests).
	now func() time.Time
}

const vapidKeyName = "vapid_private_key"

// NewPush loads (or generates and stores) the VAPID key. It returns nil, nil when push is disabled.
func NewPush(ctx context.Context, db DB, cfg PushConfig, log *slog.Logger) (*Push, error) {
	if cfg.Subject == "" {
		return nil, nil
	}
	if !strings.HasPrefix(cfg.Subject, "mailto:") && !strings.HasPrefix(cfg.Subject, "https:") {
		return nil, fmt.Errorf("VAPID_SUBJECT must start with mailto: or https:")
	}
	var key *ecdsa.PrivateKey
	if cfg.PrivateKey != "" {
		d, err := b64.DecodeString(strings.TrimRight(cfg.PrivateKey, "="))
		if err != nil || len(d) != 32 {
			return nil, fmt.Errorf("VAPID_PRIVATE_KEY must be base64url of 32 bytes")
		}
		if key, err = vapidKeyFromScalar(d); err != nil {
			return nil, fmt.Errorf("VAPID_PRIVATE_KEY: %w", err)
		}
	} else {
		// Insert-if-absent then read back: instances starting together agree on one key.
		gen, err := ecdsa.GenerateKey(elliptic.P256(), rand.Reader)
		if err != nil {
			return nil, err
		}
		raw, err := gen.Bytes()
		if err != nil {
			return nil, err
		}
		if _, err := db.Exec(ctx, `insert into server_keys (name, value) values ($1, $2) on conflict (name) do nothing`,
			vapidKeyName, b64.EncodeToString(raw)); err != nil {
			return nil, err
		}
		var stored string
		if err := db.QueryRow(ctx, `select value from server_keys where name = $1`, vapidKeyName).Scan(&stored); err != nil {
			return nil, err
		}
		d, err := b64.DecodeString(stored)
		if err != nil {
			return nil, err
		}
		if key, err = vapidKeyFromScalar(d); err != nil {
			return nil, err
		}
	}
	pub, err := vapidPublic(key)
	if err != nil {
		return nil, err
	}
	if log == nil {
		log = slog.New(slog.DiscardHandler)
	}
	return &Push{
		key: key, public: pub, subject: cfg.Subject, insecure: cfg.AllowInsecureEndpoints, log: log, now: time.Now,
		client: &http.Client{
			Timeout: 10 * time.Second,
			// A push service answers directly; never follow redirects to other hosts.
			CheckRedirect: func(*http.Request, []*http.Request) error { return http.ErrUseLastResponse },
		},
	}, nil
}

// PushPayloadDto is the JSON of every push (PushPayload in the contract).
type PushPayloadDto struct {
	Title string `json:"title"`
	Body  string `json:"body"`
	Tag   string `json:"tag"`
	URL   string `json:"url"`
}

func restPayload(locale, sessionName, sessionID string) PushPayloadDto {
	p := PushPayloadDto{Tag: "forge-rest", URL: "/train/live/" + sessionID}
	if locale == "en" {
		p.Title, p.Body = "Rest is over", sessionName+": tap to continue with your next set."
	} else {
		p.Title, p.Body = "Descanso terminado", sessionName+": toca para seguir con la siguiente serie."
	}
	return p
}

func testPayload(locale string) PushPayloadDto {
	p := PushPayloadDto{Tag: "forge-test", URL: "/profile"}
	if locale == "en" {
		p.Title, p.Body = "Alerts are on", "This is how you'll be told your rest is over."
	} else {
		p.Title, p.Body = "Avisos activados", "Así te avisaremos cuando termine el descanso."
	}
	return p
}

type pushSub struct {
	ID, Endpoint, P256dh, Auth, Locale string
}

type sendResult int

const (
	sendOK sendResult = iota
	sendGone
	sendFailed
)

// send delivers one payload to one subscription. 404/410 mean the subscription is dead.
func (p *Push) send(ctx context.Context, sub pushSub, payload PushPayloadDto) sendResult {
	uaPub, err1 := b64.DecodeString(sub.P256dh)
	auth, err2 := b64.DecodeString(sub.Auth)
	if err1 != nil || err2 != nil {
		p.log.Error("push: stored keys unreadable", "subscription", sub.ID)
		return sendFailed
	}
	plain, _ := json.Marshal(payload)
	body, err := encryptPayload(plain, uaPub, auth)
	if err != nil {
		p.log.Error("push: encrypt", "subscription", sub.ID, "err", err)
		return sendFailed
	}
	jwt, err := vapidJWT(p.key, p.subject, sub.Endpoint, p.now())
	if err != nil {
		p.log.Error("push: jwt", "subscription", sub.ID, "err", err)
		return sendFailed
	}
	req, err := http.NewRequestWithContext(ctx, http.MethodPost, sub.Endpoint, bytes.NewReader(body))
	if err != nil {
		return sendFailed
	}
	req.Header.Set("Authorization", "vapid t="+jwt+", k="+p.public)
	req.Header.Set("Content-Encoding", "aes128gcm")
	req.Header.Set("Content-Type", "application/octet-stream")
	req.Header.Set("TTL", "120")
	req.Header.Set("Urgency", "high")
	req.Header.Set("Topic", payload.Tag) // replaces an undelivered earlier push of the same kind
	res, err := p.client.Do(req)
	if err != nil {
		p.log.Warn("push: request failed", "subscription", sub.ID, "err", err)
		return sendFailed
	}
	defer res.Body.Close()
	_, _ = io.Copy(io.Discard, io.LimitReader(res.Body, 4096))
	switch res.StatusCode {
	case http.StatusOK, http.StatusCreated, http.StatusAccepted:
		return sendOK
	case http.StatusNotFound, http.StatusGone:
		return sendGone
	}
	p.log.Warn("push: rejected", "subscription", sub.ID, "status", res.StatusCode)
	return sendFailed
}

// sendAll sends to every subscription (bounded concurrency), stores the outcome
// and returns how many were delivered. payload builds the message for a locale.
func (p *Push) sendAll(ctx context.Context, db DB, subs []pushSub, payload func(locale string) PushPayloadDto) int {
	var (
		wg   sync.WaitGroup
		mu   sync.Mutex
		sent int
		gate = make(chan struct{}, 8)
	)
	for _, sub := range subs {
		wg.Add(1)
		gate <- struct{}{}
		go func() {
			defer wg.Done()
			defer func() { <-gate }()
			switch p.send(ctx, sub, payload(sub.Locale)) {
			case sendOK:
				mu.Lock()
				sent++
				mu.Unlock()
				_, _ = db.Exec(ctx, `update push_subscriptions set last_success_at = now() where id = $1`, sub.ID)
			case sendGone:
				_, _ = db.Exec(ctx, `delete from push_subscriptions where id = $1`, sub.ID)
			}
		}()
	}
	wg.Wait()
	return sent
}

func userSubscriptions(ctx context.Context, db DB, userID string) ([]pushSub, error) {
	rows, err := db.Query(ctx, `select id, endpoint, p256dh, auth, locale from push_subscriptions where user_id = $1 order by created_at`, userID)
	return collect(rows, err, func(row pgx.Row) (pushSub, error) {
		var s pushSub
		return s, row.Scan(&s.ID, &s.Endpoint, &s.P256dh, &s.Auth, &s.Locale)
	})
}

// ── Scheduler ───────────────────────────────────────────────────────────────

// restAlert is a rest that just ended and has not been notified.
type restAlert struct {
	SessionID, Name, UserID string
}

// claimDueRests marks as notified, and returns, the open sessions whose rest
// ended at most 2 minutes before now. FOR UPDATE SKIP LOCKED plus the mark in
// the same transaction make each (session, rest_ends_at) go to one instance only.
func claimDueRests(ctx context.Context, db DB, now time.Time) ([]restAlert, error) {
	return inTx(ctx, db, func(tx DB) ([]restAlert, error) {
		rows, err := tx.Query(ctx, `select s.id, s.name_snapshot, a.user_id
			from workout_sessions s join athletes a on a.id = s.athlete_id
			where s.status in ('inProgress', 'paused')
			  and s.rest_ends_at <= $1 and s.rest_ends_at > $1 - interval '2 minutes'
			  and s.rest_alert_for is distinct from s.rest_ends_at
			for update of s skip locked`, now)
		due, err := collect(rows, err, func(row pgx.Row) (restAlert, error) {
			var d restAlert
			return d, row.Scan(&d.SessionID, &d.Name, &d.UserID)
		})
		if err != nil || len(due) == 0 {
			return nil, err
		}
		ids := make([]string, len(due))
		for i, d := range due {
			ids[i] = d.SessionID
		}
		_, err = tx.Exec(ctx, `update workout_sessions set rest_alert_for = rest_ends_at where id = any($1::uuid[])`, ids)
		return due, err
	})
}

// tick sends the alerts due at now.
func (p *Push) tick(ctx context.Context, db DB, now time.Time) error {
	due, err := claimDueRests(ctx, db, now)
	if err != nil {
		return err
	}
	for _, d := range due {
		go func() {
			subs, err := userSubscriptions(ctx, db, d.UserID)
			if err != nil {
				p.log.Error("push: subscriptions", "err", err)
				return
			}
			p.sendAll(ctx, db, subs, func(l string) PushPayloadDto { return restPayload(l, d.Name, d.SessionID) })
		}()
	}
	return nil
}

// RunScheduler sends rest-end alerts every interval until ctx ends.
func (p *Push) RunScheduler(ctx context.Context, db DB, interval time.Duration) {
	t := time.NewTicker(interval)
	defer t.Stop()
	for {
		select {
		case <-ctx.Done():
			return
		case <-t.C:
			if err := p.tick(ctx, db, p.now()); err != nil && ctx.Err() == nil {
				p.log.Error("push: scheduler", "err", err)
			}
		}
	}
}

// ── Routes ──────────────────────────────────────────────────────────────────

type pushConfigDto struct {
	Enabled   bool    `json:"enabled"`
	PublicKey *string `json:"publicKey"`
}

func (s *Server) pushConfig(*request) (any, error) {
	if s.cfg.Push == nil {
		return pushConfigDto{}, nil
	}
	return pushConfigDto{Enabled: true, PublicKey: &s.cfg.Push.public}, nil
}

// pushReady returns the push sender for a signed-in caller.
func (s *Server) pushReady(r *request) (*user, *Push, error) {
	u, err := r.authed()
	if err != nil {
		return nil, nil, err
	}
	if s.cfg.Push == nil {
		return nil, nil, conflict("push_disabled", "Push notifications are not configured on this server")
	}
	return u, s.cfg.Push, nil
}

const maxSubscriptionsPerUser = 20

func (p *Push) validEndpoint(f *fields, name string) string {
	e := f.str(name, 1, 2000)
	if e == "" {
		return e
	}
	u, err := url.Parse(e)
	if err != nil || u.Host == "" || u.User != nil || (u.Scheme != "https" && !(p.insecure && u.Scheme == "http")) {
		f.fail(name, "Invalid input: expected an absolute https URL")
	}
	return e
}

// b64Bytes validates a base64url field of exactly n bytes.
func b64Bytes(f *fields, name string, n int) string {
	v := f.str(name, 1, 200)
	if v == "" {
		return v
	}
	d, err := b64.DecodeString(strings.TrimRight(v, "="))
	if err != nil || len(d) != n {
		f.fail(name, fmt.Sprintf("Invalid input: expected base64url of %d bytes", n))
		return v
	}
	if n == 65 && d[0] != 4 {
		f.fail(name, "Invalid input: expected an uncompressed P-256 point")
	}
	return strings.TrimRight(v, "=")
}

func (s *Server) pushSubscribe(r *request) (any, error) {
	u, p, err := s.pushReady(r)
	if err != nil {
		return nil, err
	}
	f, err := r.body()
	if err != nil {
		return nil, err
	}
	endpoint := p.validEndpoint(f, "endpoint")
	var p256dh, auth string
	if keys := f.obj("keys", false); keys != nil {
		p256dh = b64Bytes(keys, "p256dh", 65)
		auth = b64Bytes(keys, "auth", 16)
	}
	locale := f.enum("locale", []string{"es", "en"})
	if err := f.done(); err != nil {
		return nil, err
	}
	ctx := r.Context()
	_, err = inTx(ctx, s.db, func(tx DB) (struct{}, error) {
		// The endpoint is unique: subscribing from another account re-assigns it.
		if _, err := tx.Exec(ctx, `insert into push_subscriptions (id, user_id, endpoint, p256dh, auth, locale)
			values ($1, $2, $3, $4, $5, $6)
			on conflict (endpoint) do update set user_id = $2, p256dh = $4, auth = $5, locale = $6`,
			newID(), u.ID, endpoint, p256dh, auth, locale); err != nil {
			return struct{}{}, err
		}
		// Keep the newest ones only.
		_, err := tx.Exec(ctx, `delete from push_subscriptions where user_id = $1 and id in (
			select id from push_subscriptions where user_id = $1 order by created_at desc, id desc offset $2)`,
			u.ID, maxSubscriptionsPerUser)
		return struct{}{}, err
	})
	if err != nil {
		return nil, err
	}
	return created{map[string]bool{"ok": true}}, nil
}

func (s *Server) pushRemove(r *request) (any, error) {
	u, p, err := s.pushReady(r)
	if err != nil {
		return nil, err
	}
	f, err := r.body()
	if err != nil {
		return nil, err
	}
	endpoint := f.str("endpoint", 1, 2000)
	if err := f.done(); err != nil {
		return nil, err
	}
	_ = p
	if _, err := s.db.Exec(r.Context(), `delete from push_subscriptions where endpoint = $1 and user_id = $2`, endpoint, u.ID); err != nil {
		return nil, err
	}
	return map[string]bool{"ok": true}, nil
}

func (s *Server) pushTest(r *request) (any, error) {
	u, p, err := s.pushReady(r)
	if err != nil {
		return nil, err
	}
	subs, err := userSubscriptions(r.Context(), s.db, u.ID)
	if err != nil {
		return nil, err
	}
	sent := p.sendAll(r.Context(), s.db, subs, testPayload)
	return map[string]int{"sent": sent}, nil
}
