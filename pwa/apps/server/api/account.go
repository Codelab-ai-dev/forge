package api

// Account: email verification, password reset/change, export/import, deletion,
// client error reports.

import (
	"bytes"
	"context"
	"crypto/rand"
	"encoding/csv"
	"encoding/json"
	"errors"
	"fmt"
	"io"
	"net/http"
	"strings"
	"time"
	"unicode/utf8"

	"github.com/jackc/pgx/v5"
	"github.com/jackc/pgx/v5/pgconn"
)

func notImplemented() error { return fail("not_implemented", "Not implemented", 501) }

const (
	verifyTTL         = 48 * time.Hour
	resetTTL          = time.Hour
	verifySendsPerHr  = 3
	resetMailsPerHour = 3
	minNewPassword    = 10
	maxPassword       = 200
)

func (s *Server) authConfig(*request) (any, error) {
	return map[string]bool{"allowRegistration": s.cfg.AllowRegistration, "emailEnabled": s.cfg.Mailer != nil}, nil
}

// ── Tokens ──────────────────────────────────────────────────────────────────

// newEmailToken stores a single-use token (as a sha256 hash) and returns it.
func newEmailToken(ctx context.Context, db DB, userID, purpose, email string, ttl time.Duration) (string, error) {
	buf := make([]byte, 32)
	_, _ = rand.Read(buf)
	token := b64.EncodeToString(buf)
	at := now()
	_, err := db.Exec(ctx, `insert into email_tokens (token_hash, user_id, purpose, email, created_at, expires_at)
		values ($1, $2, $3, $4, $5, $6)`, tokenHash(token), userID, purpose, email, at, at.Add(ttl))
	return token, err
}

// tokenLink is the web link of a token: ${PUBLIC_URL}/<path>?token=<token>.
func tokenLink(publicURL, path, token string) string {
	return strings.TrimRight(publicURL, "/") + "/" + path + "?token=" + token
}

// sendAsync delivers a message off the request path; failures are only logged.
func (s *Server) sendAsync(m Mail) {
	if s.cfg.Mailer == nil {
		return
	}
	go func() {
		ctx, cancel := context.WithTimeout(context.Background(), 40*time.Second)
		defer cancel()
		if err := s.cfg.Mailer.Send(ctx, m); err != nil {
			s.log.Error("send email failed", "subject", m.Subject, "err", err)
		}
	}()
}

// sendVerificationMail creates a verification token and sends the email (synchronously).
func (s *Server) sendVerificationMail(ctx context.Context, userID, email, locale string) error {
	token, err := newEmailToken(ctx, s.db, userID, "verify", email, verifyTTL)
	if err != nil {
		return err
	}
	return s.cfg.Mailer.Send(ctx, verifyMail(locale, email, tokenLink(s.cfg.PublicURL, "verify-email", token)))
}

// localeOf reads the optional `locale` field ('es' default).
func localeOf(f *fields) string {
	var l string
	if raw, ok := f.m["locale"]; ok {
		_ = json.Unmarshal(raw, &l)
	}
	return normalizeLocale(l)
}

func (s *Server) sendVerification(r *request) (any, error) {
	u, err := r.authed()
	if err != nil {
		return nil, err
	}
	f, err := r.body()
	if err != nil {
		return nil, err
	}
	if s.cfg.Mailer == nil {
		return nil, fail("email_disabled", "Email is not configured on this server", http.StatusServiceUnavailable)
	}
	if u.EmailVerified {
		return nil, conflict("already_verified", "Email already verified")
	}
	var n int
	if err := s.db.QueryRow(r.Context(), `select count(*) from email_tokens where user_id = $1 and purpose = 'verify'
		and created_at > now() - interval '1 hour'`, u.ID).Scan(&n); err != nil {
		return nil, err
	}
	if n >= verifySendsPerHr {
		return nil, fail("rate_limited", "Too many verification emails, try again later", http.StatusTooManyRequests)
	}
	if err := s.sendVerificationMail(r.Context(), u.ID, u.Email, localeOf(f)); err != nil {
		s.log.Error("send verification failed", "user_id", u.ID, "err", err)
		return nil, fail("send_failed", "The email could not be sent", http.StatusBadGateway)
	}
	return map[string]bool{"ok": true}, nil
}

func invalidToken() error {
	return fail("invalid_token", "The link is invalid or has expired", http.StatusBadRequest)
}

func (s *Server) verifyEmail(r *request) (any, error) {
	f, err := r.body()
	if err != nil {
		return nil, err
	}
	token := f.str("token", 1, 200)
	if err := f.done(); err != nil {
		return nil, err
	}
	_, err = inTx(r.Context(), s.db, func(tx DB) (struct{}, error) {
		var userID, email string
		err := tx.QueryRow(r.Context(), `update email_tokens set used_at = now()
			where token_hash = $1 and purpose = 'verify' and used_at is null and expires_at > now()
			returning user_id, email`, tokenHash(token)).Scan(&userID, &email)
		if errors.Is(err, pgx.ErrNoRows) {
			return struct{}{}, invalidToken()
		}
		if err != nil {
			return struct{}{}, err
		}
		_, err = tx.Exec(r.Context(), `update users set email_verified_at = coalesce(email_verified_at, now()), updated_at = now()
			where id = $1 and email = $2`, userID, email)
		return struct{}{}, err
	})
	if err != nil {
		return nil, err
	}
	return map[string]bool{"ok": true}, nil
}

func (s *Server) forgotPassword(r *request) (any, error) {
	f, err := r.body()
	if err != nil {
		return nil, err
	}
	email := strings.ToLower(strings.TrimSpace(f.str("email", 0, 320)))
	if err := f.done(); err != nil {
		return nil, err
	}
	locale := localeOf(f)
	// Everything else runs after the response so timing does not tell whether the account exists.
	if s.cfg.Mailer != nil && validEmail(email) {
		go s.issueReset(email, locale)
	}
	return map[string]bool{"ok": true}, nil
}

func (s *Server) issueReset(email, locale string) {
	ctx, cancel := context.WithTimeout(context.Background(), 40*time.Second)
	defer cancel()
	var id string
	err := s.db.QueryRow(ctx, `select id from users where email = $1`, email).Scan(&id)
	if errors.Is(err, pgx.ErrNoRows) {
		return
	}
	if err != nil {
		s.log.Error("password reset lookup failed", "err", err)
		return
	}
	var n int
	if err := s.db.QueryRow(ctx, `select count(*) from email_tokens where user_id = $1 and purpose = 'reset'
		and created_at > now() - interval '1 hour'`, id).Scan(&n); err != nil || n >= resetMailsPerHour {
		return
	}
	token, err := newEmailToken(ctx, s.db, id, "reset", email, resetTTL)
	if err != nil {
		s.log.Error("password reset token failed", "err", err)
		return
	}
	if err := s.cfg.Mailer.Send(ctx, resetMail(locale, email, tokenLink(s.cfg.PublicURL, "reset-password", token))); err != nil {
		s.log.Error("send reset email failed", "user_id", id, "err", err)
	}
}

func (s *Server) resetPassword(r *request) (any, error) {
	f, err := r.body()
	if err != nil {
		return nil, err
	}
	token := f.str("token", 1, 200)
	password := f.str("password", minNewPassword, maxPassword)
	if err := f.done(); err != nil {
		return nil, err
	}
	var ok bool
	if err := s.db.QueryRow(r.Context(), `select exists (select 1 from email_tokens where token_hash = $1
		and purpose = 'reset' and used_at is null and expires_at > now())`, tokenHash(token)).Scan(&ok); err != nil {
		return nil, err
	}
	if !ok {
		return nil, invalidToken()
	}
	hash, err := hashPassword(r.Context(), password)
	if err != nil {
		return nil, err
	}
	_, err = inTx(r.Context(), s.db, func(tx DB) (struct{}, error) {
		var userID, email string
		err := tx.QueryRow(r.Context(), `update email_tokens set used_at = now()
			where token_hash = $1 and purpose = 'reset' and used_at is null and expires_at > now()
			returning user_id, email`, tokenHash(token)).Scan(&userID, &email)
		if errors.Is(err, pgx.ErrNoRows) {
			return struct{}{}, invalidToken()
		}
		if err != nil {
			return struct{}{}, err
		}
		// The mailbox received the link: the address is verified (unless it changed meanwhile).
		if _, err := tx.Exec(r.Context(), `update users set password_hash = $2, updated_at = now(),
			email_verified_at = case when email = $3 then coalesce(email_verified_at, now()) else email_verified_at end
			where id = $1`, userID, hash, email); err != nil {
			return struct{}{}, err
		}
		if _, err := tx.Exec(r.Context(), `delete from auth_sessions where user_id = $1`, userID); err != nil {
			return struct{}{}, err
		}
		_, err = tx.Exec(r.Context(), `update email_tokens set used_at = now()
			where user_id = $1 and purpose = 'reset' and used_at is null`, userID)
		return struct{}{}, err
	})
	if err != nil {
		return nil, err
	}
	return map[string]bool{"ok": true}, nil
}

func wrongPassword() error {
	return fail("wrong_password", "The password is incorrect", http.StatusBadRequest)
}

func (s *Server) changePassword(r *request) (any, error) {
	u, err := r.authed()
	if err != nil {
		return nil, err
	}
	f, err := r.body()
	if err != nil {
		return nil, err
	}
	current := f.str("currentPassword", 1, maxPassword)
	next := f.str("newPassword", minNewPassword, maxPassword)
	if err := f.done(); err != nil {
		return nil, err
	}
	var stored string
	if err := s.db.QueryRow(r.Context(), `select password_hash from users where id = $1`, u.ID).Scan(&stored); err != nil {
		return nil, err
	}
	ok, err := verifyPassword(r.Context(), current, stored)
	if err != nil {
		return nil, err
	}
	if !ok {
		return nil, wrongPassword()
	}
	hash, err := hashPassword(r.Context(), next)
	if err != nil {
		return nil, err
	}
	keep := ""
	if c, err := r.Cookie(cookieName); err == nil {
		keep = tokenHash(c.Value)
	}
	_, err = inTx(r.Context(), s.db, func(tx DB) (struct{}, error) {
		if _, err := tx.Exec(r.Context(), `update users set password_hash = $2, updated_at = now() where id = $1`, u.ID, hash); err != nil {
			return struct{}{}, err
		}
		_, err := tx.Exec(r.Context(), `delete from auth_sessions where user_id = $1 and token_hash <> $2`, u.ID, keep)
		return struct{}{}, err
	})
	if err != nil {
		return nil, err
	}
	return map[string]bool{"ok": true}, nil
}

// ── Export / import ─────────────────────────────────────────────────────────

const (
	subA = `(select id from athletes where user_id = $1)`
	subP = `(select id from training_programs where athlete_id in ` + subA + ` or owner_user_id = $1)`
	subT = `(select id from workout_templates where program_id in ` + subP + `)`
	subS = `(select id from workout_sessions where athlete_id in ` + subA + `)`
)

// ref is a foreign key into another exported table. builtin: the id may also
// be a built-in library row (owner_user_id is null).
type ref struct {
	col, parent string
	builtin     bool
}

// tableSpec describes one exported table. Order is FK-safe for import.
type tableSpec struct {
	name  string
	where string // selects the user's rows; $1 is the user id
	refs  []ref
	// athleteCol: the column holding the athlete id (rewritten on import).
	athleteCol bool
	hasID      bool
}

var exportTables = []tableSpec{
	{name: "athletes", where: `user_id = $1`, hasID: true},
	{name: "exercises", where: `owner_user_id = $1`, hasID: true},
	{name: "mobility_exercises", where: `owner_user_id = $1`, hasID: true},
	{name: "exercise_alternatives", where: `exercise_id in (select id from exercises where owner_user_id = $1)`,
		refs: []ref{{"exercise_id", "exercises", false}, {"alternative_id", "exercises", true}}},
	{name: "training_programs", where: `id in ` + subP, hasID: true},
	{name: "training_phases", where: `program_id in ` + subP, hasID: true, refs: []ref{{"program_id", "training_programs", false}}},
	{name: "training_weeks", where: `program_id in ` + subP, hasID: true,
		refs: []ref{{"program_id", "training_programs", false}, {"phase_id", "training_phases", false}}},
	{name: "workout_templates", where: `program_id in ` + subP, hasID: true, refs: []ref{{"program_id", "training_programs", false}}},
	{name: "workout_template_exercises", where: `template_id in ` + subT, hasID: true,
		refs: []ref{{"template_id", "workout_templates", false}, {"exercise_id", "exercises", true}, {"mobility_exercise_id", "mobility_exercises", true}}},
	{name: "cardio_prescriptions", where: `template_id in ` + subT, hasID: true, refs: []ref{{"template_id", "workout_templates", false}}},
	{name: "scheduled_workouts", where: `program_id in ` + subP, hasID: true,
		refs: []ref{{"program_id", "training_programs", false}, {"template_id", "workout_templates", false}}},
	{name: "workout_sessions", where: `athlete_id in ` + subA, hasID: true, athleteCol: true,
		refs: []ref{{"scheduled_workout_id", "scheduled_workouts", false}, {"program_id", "training_programs", false}}},
	{name: "workout_session_exercises", where: `session_id in ` + subS, hasID: true,
		refs: []ref{{"session_id", "workout_sessions", false}, {"exercise_id", "exercises", true}, {"substituted_exercise_id", "exercises", true}}},
	{name: "workout_sets", where: `session_exercise_id in (select id from workout_session_exercises where session_id in ` + subS + `)`, hasID: true,
		refs: []ref{{"session_exercise_id", "workout_session_exercises", false}}},
	{name: "cardio_sessions", where: `athlete_id in ` + subA, hasID: true, athleteCol: true,
		refs: []ref{{"scheduled_workout_id", "scheduled_workouts", false}, {"workout_session_id", "workout_sessions", false}}},
	{name: "cardio_intervals", where: `cardio_session_id in (select id from cardio_sessions where athlete_id in ` + subA + `)`, hasID: true,
		refs: []ref{{"cardio_session_id", "cardio_sessions", false}}},
	{name: "mobility_sessions", where: `athlete_id in ` + subA, hasID: true, athleteCol: true,
		refs: []ref{{"scheduled_workout_id", "scheduled_workouts", false}}},
	{name: "mobility_session_entries", where: `mobility_session_id in (select id from mobility_sessions where athlete_id in ` + subA + `)`, hasID: true,
		refs: []ref{{"mobility_session_id", "mobility_sessions", false}, {"mobility_exercise_id", "mobility_exercises", true}}},
	{name: "soccer_performance_sessions", where: `athlete_id in ` + subA, hasID: true, athleteCol: true,
		refs: []ref{{"scheduled_workout_id", "scheduled_workouts", false}}},
	{name: "sprint_records", where: `soccer_session_id in (select id from soccer_performance_sessions where athlete_id in ` + subA + `)`, hasID: true,
		refs: []ref{{"soccer_session_id", "soccer_performance_sessions", false}}},
	{name: "athlete_measurements", where: `athlete_id in ` + subA, hasID: true, athleteCol: true},
	{name: "recovery_checkins", where: `athlete_id in ` + subA, hasID: true, athleteCol: true},
	{name: "personal_records", where: `athlete_id in ` + subA, hasID: true, athleteCol: true,
		refs: []ref{{"exercise_id", "exercises", true}, {"workout_set_id", "workout_sets", false}}},
	{name: "progression_recommendations", where: `athlete_id in ` + subA, hasID: true, athleteCol: true,
		refs: []ref{{"exercise_id", "exercises", true}, {"based_on_session_id", "workout_sessions", false}}},
	// ref_key of a 'session' analysis is a session id: it is only meaningful with the sessions of the same export.
	{name: "ai_analyses", where: `athlete_id in ` + subA, hasID: true, athleteCol: true},
}

func (s *Server) exportAccount(r *request) (any, error) {
	u, err := r.authed()
	if err != nil {
		return nil, err
	}
	format := r.URL.Query().Get("format")
	if format == "" {
		format = "json"
	}
	if format != "json" && format != "csv" {
		return nil, invalid("format must be json or csv")
	}
	day := now().UTC().Format("2006-01-02")
	h := r.w.Header()
	h.Set("Cache-Control", "no-store")
	if format == "csv" {
		body, err := s.exportCSV(r.Context(), u.ID)
		if err != nil {
			return nil, err
		}
		h.Set("Content-Type", "text/csv; charset=utf-8")
		h.Set("Content-Disposition", `attachment; filename="forge-export-`+day+`.csv"`)
		_, _ = r.w.Write(body)
		return responded{}, nil
	}
	body, err := s.exportJSON(r.Context(), u.ID, u.Email)
	if err != nil {
		return nil, err
	}
	h.Set("Content-Type", "application/json; charset=utf-8")
	h.Set("Content-Disposition", `attachment; filename="forge-export-`+day+`.json"`)
	_, _ = r.w.Write(body)
	return responded{}, nil
}

func (s *Server) exportJSON(ctx context.Context, userID, email string) ([]byte, error) {
	rows, err := inTx(ctx, s.db, func(tx DB) (map[string]json.RawMessage, error) {
		if _, err := tx.Exec(ctx, `set transaction isolation level repeatable read`); err != nil {
			return nil, err
		}
		out := map[string]json.RawMessage{}
		var raw json.RawMessage
		if err := tx.QueryRow(ctx, `select coalesce(jsonb_agg(to_jsonb(t) - 'password_hash'), '[]'::jsonb) from users t where id = $1`, userID).Scan(&raw); err != nil {
			return nil, err
		}
		out["users"] = raw
		for _, t := range exportTables {
			var raw json.RawMessage
			if err := tx.QueryRow(ctx, `select coalesce(jsonb_agg(to_jsonb(t)), '[]'::jsonb) from `+t.name+` t where `+t.where, userID).Scan(&raw); err != nil {
				return nil, fmt.Errorf("export %s: %w", t.name, err)
			}
			out[t.name] = raw
		}
		return out, nil
	})
	if err != nil {
		return nil, err
	}
	emailJSON, _ := json.Marshal(email)
	var b bytes.Buffer
	b.WriteString(`{"format":"forge-export","version":1,"exportedAt":"` + now().UTC().Format("2006-01-02T15:04:05.000Z") + `","email":`)
	b.Write(emailJSON)
	b.WriteString(`,"tables":{`)
	names := append([]string{"users"}, func() []string {
		var n []string
		for _, t := range exportTables {
			n = append(n, t.name)
		}
		return n
	}()...)
	for i, n := range names {
		if i > 0 {
			b.WriteByte(',')
		}
		b.WriteString(`"` + n + `":`)
		b.Write(rows[n])
	}
	b.WriteString("}}\n")
	return b.Bytes(), nil
}

// csvCell neutralises spreadsheet formulas in free text.
func csvCell(s string) string {
	if s != "" && strings.ContainsRune("=+-@\t\r", rune(s[0])) {
		return "'" + s
	}
	return s
}

var csvHeader = []string{"date", "session", "exercise", "set_number", "set_type", "weight", "unit", "reps", "rir", "rpe", "notes"}

func (s *Server) exportCSV(ctx context.Context, userID string) ([]byte, error) {
	rows, err := s.db.Query(ctx, `select s.performed_on::text, s.name_snapshot, e.name_snapshot, st.set_number, st.set_type,
			st.weight, st.unit, st.reps, st.rir, st.rpe, st.notes
		from workout_sets st
		join workout_session_exercises e on e.id = st.session_exercise_id
		join workout_sessions s on s.id = e.session_id
		where s.athlete_id in `+subA+` and st.status = 'completed'
		order by s.performed_on, s.started_at, e.sort_order, st.set_number`, userID)
	if err != nil {
		return nil, err
	}
	defer rows.Close()
	var b bytes.Buffer
	w := csv.NewWriter(&b)
	_ = w.Write(csvHeader)
	for rows.Next() {
		var date, session, exercise, setType, unit string
		var n int
		var weight, rpe *float64
		var reps, rir *int
		var notes *string
		if err := rows.Scan(&date, &session, &exercise, &n, &setType, &weight, &unit, &reps, &rir, &rpe, &notes); err != nil {
			return nil, err
		}
		rec := []string{date, csvCell(session), csvCell(exercise), fmt.Sprint(n), setType, fmtNum(weight), unit, fmtInt(reps), fmtInt(rir), fmtNum(rpe), ""}
		if notes != nil {
			rec[10] = csvCell(*notes)
		}
		_ = w.Write(rec)
	}
	if err := rows.Err(); err != nil {
		return nil, err
	}
	w.Flush()
	return b.Bytes(), w.Error()
}

func fmtNum(v *float64) string {
	if v == nil {
		return ""
	}
	return strings.TrimRight(strings.TrimRight(fmt.Sprintf("%.3f", *v), "0"), ".")
}

func fmtInt(v *int) string {
	if v == nil {
		return ""
	}
	return fmt.Sprint(*v)
}

func invalidExport(msg string) error {
	return fail("invalid_export", msg, http.StatusBadRequest)
}

type accountExport struct {
	Format  string                      `json:"format"`
	Version int                         `json:"version"`
	Tables  map[string][]map[string]any `json:"tables"`
}

func (s *Server) importAccount(r *request) (any, error) {
	u, err := r.authed()
	if err != nil {
		return nil, err
	}
	raw, err := io.ReadAll(r.Body)
	if err != nil {
		var mb *http.MaxBytesError
		if errors.As(err, &mb) {
			return nil, fail("request_error", "Request body is too large", http.StatusRequestEntityTooLarge)
		}
		return nil, invalid("Unreadable body")
	}
	var in accountExport
	dec := json.NewDecoder(bytes.NewReader(raw))
	dec.UseNumber()
	if err := dec.Decode(&in); err != nil || in.Format != "forge-export" || in.Version != 1 || in.Tables == nil {
		return nil, invalidExport("Not a FORGE export (format 'forge-export', version 1)")
	}
	known := map[string]bool{"users": true}
	for _, t := range exportTables {
		known[t.name] = true
	}
	for name := range in.Tables {
		if !known[name] {
			return nil, invalidExport("Unknown table: " + name)
		}
	}
	counts, err := inTx(r.Context(), s.db, func(tx DB) (map[string]int, error) {
		return s.importRows(r.Context(), tx, u.ID, in.Tables)
	})
	if err != nil {
		var pe *pgconn.PgError
		var fe *ForgeError
		switch {
		case errors.As(err, &fe):
			return nil, err
		case errors.As(err, &pe) && pe.Code == "23505":
			return nil, conflict("already_imported", "Some of these rows already exist")
		case errors.As(err, &pe) && (strings.HasPrefix(pe.Code, "22") || strings.HasPrefix(pe.Code, "23")):
			return nil, invalidExport("Invalid data" + importDetail(pe))
		}
		return nil, err
	}
	return created{map[string]any{"counts": counts}}, nil
}

func importDetail(pe *pgconn.PgError) string {
	if pe.TableName != "" {
		return " in " + pe.TableName
	}
	return ""
}

func (s *Server) importRows(ctx context.Context, tx DB, userID string, tables map[string][]map[string]any) (map[string]int, error) {
	if _, err := tx.Exec(ctx, `select pg_advisory_xact_lock(hashtext($1))`, "forge-import:"+userID); err != nil {
		return nil, err
	}
	var has bool
	if err := tx.QueryRow(ctx, `select exists (select 1 from athletes where user_id = $1)`, userID).Scan(&has); err != nil {
		return nil, err
	}
	if has {
		return nil, conflict("account_not_empty", "This account already has data")
	}
	if len(tables["athletes"]) > 1 {
		return nil, invalidExport("An export has at most one athlete")
	}
	athleteID := ""
	if len(tables["athletes"]) == 1 {
		athleteID, _ = tables["athletes"][0]["id"].(string)
		if !isUUID(athleteID) {
			return nil, invalidExport("Invalid athlete id")
		}
	}
	// Ids per table, to check every foreign key stays inside the import (or the built-in library).
	ids := map[string]map[string]bool{}
	for _, t := range exportTables {
		if !t.hasID {
			continue
		}
		set := map[string]bool{}
		for _, row := range tables[t.name] {
			id, _ := row["id"].(string)
			if !isUUID(id) {
				return nil, invalidExport("Invalid id in " + t.name)
			}
			set[id] = true
		}
		ids[t.name] = set
	}
	builtin := map[string]map[string]bool{}
	for _, name := range []string{"exercises", "mobility_exercises"} {
		set := map[string]bool{}
		rs, err := tx.Query(ctx, `select id from `+name+` where owner_user_id is null`)
		if err != nil {
			return nil, err
		}
		for rs.Next() {
			var id string
			if err := rs.Scan(&id); err != nil {
				rs.Close()
				return nil, err
			}
			set[id] = true
		}
		rs.Close()
		if err := rs.Err(); err != nil {
			return nil, err
		}
		builtin[name] = set
	}
	counts := map[string]int{}
	for _, t := range exportTables {
		rows := tables[t.name]
		if len(rows) == 0 {
			continue
		}
		for _, row := range rows {
			if err := rewriteRow(t, row, userID, athleteID); err != nil {
				return nil, err
			}
			for _, rf := range t.refs {
				v, present := row[rf.col]
				if !present || v == nil {
					continue
				}
				id, _ := v.(string)
				if !ids[rf.parent][id] && !(rf.builtin && builtin[rf.parent][id]) {
					return nil, invalidExport(fmt.Sprintf("%s.%s points outside the export", t.name, rf.col))
				}
			}
		}
		b, err := json.Marshal(rows)
		if err != nil {
			return nil, err
		}
		tag, err := tx.Exec(ctx, `insert into `+t.name+` select * from jsonb_populate_recordset(null::`+t.name+`, $1::jsonb)`, string(b))
		if err != nil {
			return nil, err
		}
		counts[t.name] = int(tag.RowsAffected())
	}
	return counts, nil
}

// rewriteRow points every user/athlete column at the caller, so an export can
// never write into someone else's account.
func rewriteRow(t tableSpec, row map[string]any, userID, athleteID string) error {
	needAthlete := func() error {
		if athleteID == "" {
			return invalidExport(t.name + " needs an athlete")
		}
		return nil
	}
	switch t.name {
	case "athletes":
		row["user_id"] = userID
	case "exercises", "mobility_exercises":
		row["owner_user_id"] = userID
	case "training_programs":
		if row["athlete_id"] != nil {
			if err := needAthlete(); err != nil {
				return err
			}
			row["athlete_id"] = athleteID
		}
		for _, c := range []string{"owner_user_id", "assigned_by_user_id"} {
			if row[c] != nil {
				row[c] = userID
			}
		}
		if row["athlete_id"] == nil && row["owner_user_id"] == nil {
			row["owner_user_id"] = userID
		}
	default:
		if t.athleteCol {
			if err := needAthlete(); err != nil {
				return err
			}
			row["athlete_id"] = athleteID
		}
	}
	return nil
}

// ── Delete ──────────────────────────────────────────────────────────────────

func (s *Server) deleteAccount(r *request) (any, error) {
	u, err := r.authed()
	if err != nil {
		return nil, err
	}
	f, err := r.body()
	if err != nil {
		return nil, err
	}
	password := f.str("password", 1, maxPassword)
	if err := f.done(); err != nil {
		return nil, err
	}
	var stored string
	if err := s.db.QueryRow(r.Context(), `select password_hash from users where id = $1`, u.ID).Scan(&stored); err != nil {
		return nil, err
	}
	ok, err := verifyPassword(r.Context(), password, stored)
	if err != nil {
		return nil, err
	}
	if !ok {
		return nil, wrongPassword()
	}
	if err := deleteUserData(r.Context(), s.db, u.ID); err != nil {
		var pe *pgconn.PgError
		if errors.As(err, &pe) && pe.Code == "23503" {
			return nil, conflict("delete_blocked", "Some of your data is still used by another account")
		}
		return nil, err
	}
	s.log.Info("account deleted", "user_id", u.ID)
	s.clearCookie(r.w)
	return map[string]bool{"ok": true}, nil
}

// deleteUserData removes the user and everything that belongs to them in one
// transaction. Most athlete FKs are ON DELETE restrict, so children go first.
func deleteUserData(ctx context.Context, db DB, userID string) error {
	_, err := inTx(ctx, db, func(tx DB) (struct{}, error) {
		for _, q := range []string{
			`delete from personal_records where athlete_id in ` + subA,
			`delete from progression_recommendations where athlete_id in ` + subA,
			`delete from workout_sessions where athlete_id in ` + subA, // sessions → exercises → sets
			`delete from cardio_sessions where athlete_id in ` + subA,
			`delete from mobility_sessions where athlete_id in ` + subA,
			`delete from soccer_performance_sessions where athlete_id in ` + subA,
			`delete from athlete_measurements where athlete_id in ` + subA,
			`delete from recovery_checkins where athlete_id in ` + subA,
			`delete from scheduled_workouts where program_id in ` + subP,
			`delete from training_programs where id in ` + subP, // phases, weeks, templates cascade
			`delete from mobility_exercises where owner_user_id = $1`,
			`delete from exercises where owner_user_id = $1`,
			`delete from athletes where user_id = $1`,
			`delete from users where id = $1`, // sessions, tokens, push, coach links/invites cascade
		} {
			if _, err := tx.Exec(ctx, q, userID); err != nil {
				return struct{}{}, err
			}
		}
		return struct{}{}, nil
	})
	return err
}

// ── Client errors ───────────────────────────────────────────────────────────

func (s *Server) clientError(r *request) (any, error) {
	if s.cfg.RateLimit && !s.clientErrs.allow(s.clientIP(r.Request)) {
		return nil, fail("rate_limited", "Too many reports", http.StatusTooManyRequests)
	}
	raw, err := io.ReadAll(r.Body)
	if err != nil {
		return nil, invalid("Unreadable body")
	}
	var in struct {
		Message    *string `json:"message"`
		Stack      *string `json:"stack"`
		URL        *string `json:"url"`
		UserAgent  *string `json:"userAgent"`
		AppVersion *string `json:"appVersion"`
	}
	if err := json.Unmarshal(raw, &in); err != nil {
		return nil, invalid("Invalid input: expected object")
	}
	val := func(p *string, name string, max int) (string, error) {
		if p == nil {
			return "", nil
		}
		if utf8.RuneCountInString(*p) > max {
			return "", invalid(fmt.Sprintf("%s is too long (max %d)", name, max))
		}
		return *p, nil
	}
	var rep [5]string
	for i, c := range []struct {
		p    *string
		name string
		max  int
	}{{in.Message, "message", 2000}, {in.Stack, "stack", 8000}, {in.URL, "url", 2000}, {in.UserAgent, "userAgent", 500}, {in.AppVersion, "appVersion", 100}} {
		if rep[i], err = val(c.p, c.name, c.max); err != nil {
			return nil, err
		}
	}
	if rep[0] == "" {
		return nil, invalid("message is required")
	}
	attrs := []any{"message", rep[0], "stack", rep[1], "url", rep[2], "user_agent", rep[3], "app_version", rep[4], "ip", s.clientIP(r.Request)}
	if r.user != nil {
		attrs = append(attrs, "user_id", r.user.ID)
	}
	s.log.Warn("client error", attrs...)
	return noContent{}, nil
}

// ResetUserPassword sets a new password for the account with this email and
// signs it out everywhere (used by the `reset-password` command).
func ResetUserPassword(ctx context.Context, db DB, email, password string) error {
	email = strings.ToLower(strings.TrimSpace(email))
	if n := utf8.RuneCountInString(password); n < minNewPassword || n > maxPassword {
		return fmt.Errorf("the password must have %d to %d characters", minNewPassword, maxPassword)
	}
	hash, err := hashPassword(ctx, password)
	if err != nil {
		return err
	}
	_, err = inTx(ctx, db, func(tx DB) (struct{}, error) {
		var id string
		err := tx.QueryRow(ctx, `update users set password_hash = $2, updated_at = now() where email = $1 returning id`, email, hash).Scan(&id)
		if errors.Is(err, pgx.ErrNoRows) {
			return struct{}{}, fmt.Errorf("no account with email %s", email)
		}
		if err != nil {
			return struct{}{}, err
		}
		_, err = tx.Exec(ctx, `delete from auth_sessions where user_id = $1`, id)
		return struct{}{}, err
	})
	return err
}
