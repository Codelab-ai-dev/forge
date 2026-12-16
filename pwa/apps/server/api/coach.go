package api

import (
	"context"
	"crypto/rand"
	"errors"
	"strings"
	"time"

	"forge/server/domain"

	"github.com/jackc/pgx/v5"
	"github.com/jackc/pgx/v5/pgconn"
)

// Coach links, invites and read-as-athlete access. Owned by the coach agent.

// coachLinked reports whether coachUserID has a coach link to athleteID.
// Shared helper: the program editor uses it for assignments.
func coachLinked(ctx context.Context, db DB, coachUserID, athleteID string) (bool, error) {
	var ok bool
	err := db.QueryRow(ctx, `select exists(select 1 from coach_links where coach_user_id = $1 and athlete_id = $2)`,
		coachUserID, athleteID).Scan(&ok)
	return ok, err
}

// requireCoach is the caller, who must have enabled the coach area (403 not_coach).
func (r *request) coach(db DB) (*user, error) {
	u, err := r.authed()
	if err != nil {
		return nil, err
	}
	var isCoach bool
	if err := db.QueryRow(r.Context(), `select is_coach from users where id = $1`, u.ID).Scan(&isCoach); err != nil {
		return nil, err
	}
	if !isCoach {
		return nil, fail("not_coach", "Enable the coach area first", 403)
	}
	return u, nil
}

const (
	inviteAlphabet = "ABCDEFGHJKLMNPQRSTUVWXYZ23456789"
	inviteTTL      = 7 * 24 * time.Hour
	maxOpenInvites = 20
)

type coachInviteDto struct {
	Code      string `json:"code"`
	CreatedAt string `json:"createdAt"`
	ExpiresAt string `json:"expiresAt"`
}

type coachAthleteDto struct {
	AthleteID     string            `json:"athleteId"`
	DisplayName   string            `json:"displayName"`
	LinkedAt      string            `json:"linkedAt"`
	ActiveProgram *activeProgramRef `json:"activeProgram"`
	LastSessionOn *Date             `json:"lastSessionOn"`
	Adherence     adherenceDto      `json:"adherence"`
	LatestCheckin *checkinRef       `json:"latestCheckin"`
}

type activeProgramRef struct {
	ID        string `json:"id"`
	Name      string `json:"name"`
	StartDate *Date  `json:"startDate"`
}

type adherenceDto struct {
	Scheduled int `json:"scheduled"`
	Done      int `json:"done"`
}

type checkinRef struct {
	Date   Date    `json:"date"`
	Status *string `json:"status"`
}

type athleteCoachDto struct {
	LinkID     string `json:"linkId"`
	CoachName  string `json:"coachName"`
	CoachEmail string `json:"coachEmail"`
	LinkedAt   string `json:"linkedAt"`
}

func newInviteCode() (string, error) {
	b := make([]byte, 8)
	if _, err := rand.Read(b); err != nil {
		return "", err
	}
	for i := range b {
		// 256 is a multiple of 32, so the modulo is unbiased.
		b[i] = inviteAlphabet[int(b[i])%len(inviteAlphabet)]
	}
	return string(b), nil
}

func (s *Server) enableCoach(r *request) (any, error) {
	u, err := r.authed()
	if err != nil {
		return nil, err
	}
	out := *u
	err = s.db.QueryRow(r.Context(), `update users set is_coach = true where id = $1
		returning email, email_verified_at is not null, is_coach`, u.ID).Scan(&out.Email, &out.EmailVerified, &out.IsCoach)
	if err != nil {
		return nil, err
	}
	return out, nil
}

func (s *Server) createInvite(r *request) (any, error) {
	u, err := r.coach(s.db)
	if err != nil {
		return nil, err
	}
	return inTx(r.Context(), s.db, func(tx DB) (any, error) {
		// Serialize per coach so the open-invite limit holds under concurrency.
		if _, err := tx.Exec(r.Context(), `select 1 from users where id = $1 for update`, u.ID); err != nil {
			return nil, err
		}
		var open int
		if err := tx.QueryRow(r.Context(), `select count(*) from coach_invites
			where coach_user_id = $1 and used_at is null and expires_at > now()`, u.ID).Scan(&open); err != nil {
			return nil, err
		}
		if open >= maxOpenInvites {
			return nil, conflict("too_many_invites", "Too many open invites; delete one first")
		}
		for range 5 {
			code, err := newInviteCode()
			if err != nil {
				return nil, err
			}
			var inv coachInviteDto
			var c, e time.Time
			sp, err := tx.Begin(r.Context())
			if err != nil {
				return nil, err
			}
			err = sp.QueryRow(r.Context(), `insert into coach_invites (id, coach_user_id, code, expires_at)
				values ($1, $2, $3, $4) returning code, created_at, expires_at`,
				newID(), u.ID, code, now().Add(inviteTTL)).Scan(&inv.Code, &c, &e)
			var pgErr *pgconn.PgError
			if errors.As(err, &pgErr) && pgErr.Code == "23505" {
				_ = sp.Rollback(r.Context())
				continue
			}
			if err != nil {
				_ = sp.Rollback(r.Context())
				return nil, err
			}
			if err := sp.Commit(r.Context()); err != nil {
				return nil, err
			}
			inv.CreatedAt, inv.ExpiresAt = iso(c), iso(e)
			return created{inv}, nil
		}
		return nil, errors.New("could not generate an invite code")
	})
}

func (s *Server) listInvites(r *request) (any, error) {
	u, err := r.coach(s.db)
	if err != nil {
		return nil, err
	}
	rows, err := s.db.Query(r.Context(), `select code, created_at, expires_at from coach_invites
		where coach_user_id = $1 and used_at is null and expires_at > now() order by created_at desc, id desc`, u.ID)
	if err != nil {
		return nil, err
	}
	defer rows.Close()
	out := []coachInviteDto{}
	for rows.Next() {
		var inv coachInviteDto
		var c, e time.Time
		if err := rows.Scan(&inv.Code, &c, &e); err != nil {
			return nil, err
		}
		inv.CreatedAt, inv.ExpiresAt = iso(c), iso(e)
		out = append(out, inv)
	}
	return out, rows.Err()
}

func (s *Server) deleteInvite(r *request) (any, error) {
	u, err := r.coach(s.db)
	if err != nil {
		return nil, err
	}
	tag, err := s.db.Exec(r.Context(), `delete from coach_invites where code = $1 and coach_user_id = $2`,
		strings.ToUpper(r.PathValue("code")), u.ID)
	if err != nil {
		return nil, err
	}
	if tag.RowsAffected() == 0 {
		return nil, notFound("Invite")
	}
	return map[string]bool{"ok": true}, nil
}

func (s *Server) coachAthletes(r *request) (any, error) {
	u, err := r.coach(s.db)
	if err != nil {
		return nil, err
	}
	today := domain.FormatDate(now().UTC())
	from := domain.AddDays(today, -27)
	rows, err := s.db.Query(r.Context(), `
		select a.id, a.display_name, l.created_at,
			p.id, p.name, p.start_date,
			(select max(d) from (
				select max(performed_on) d from workout_sessions where athlete_id = a.id and status in ('completed', 'partial')
				union all select max(performed_on) from cardio_sessions where athlete_id = a.id
				union all select max(performed_on) from mobility_sessions where athlete_id = a.id
				union all select max(performed_on) from soccer_performance_sessions where athlete_id = a.id
			) x),
			coalesce(adh.scheduled, 0), coalesce(adh.done, 0),
			c.date, c.assessed_status
		from coach_links l
		join athletes a on a.id = l.athlete_id
		left join lateral (select id, name, start_date from training_programs
			where athlete_id = a.id and status = 'active' order by updated_at desc limit 1) p on true
		left join lateral (select count(*)::int scheduled, count(*) filter (where sw.status in ('completed', 'partial'))::int done
			from scheduled_workouts sw join training_programs tp on tp.id = sw.program_id
			where tp.athlete_id = a.id and sw.session_type <> 'rest'
				and sw.scheduled_date between $2::date and $3::date) adh on true
		left join lateral (select date, assessed_status from recovery_checkins
			where athlete_id = a.id order by date desc limit 1) c on true
		where l.coach_user_id = $1
		order by lower(a.display_name), a.id`, u.ID, Date(from), Date(today))
	if err != nil {
		return nil, err
	}
	defer rows.Close()
	out := []coachAthleteDto{}
	for rows.Next() {
		var d coachAthleteDto
		var linked time.Time
		var pid, pname *string
		var pstart *Date
		var cdate *Date
		var cstatus *string
		if err := rows.Scan(&d.AthleteID, &d.DisplayName, &linked, &pid, &pname, &pstart, &d.LastSessionOn,
			&d.Adherence.Scheduled, &d.Adherence.Done, &cdate, &cstatus); err != nil {
			return nil, err
		}
		d.LinkedAt = iso(linked)
		if pid != nil {
			d.ActiveProgram = &activeProgramRef{ID: *pid, Name: *pname, StartDate: pstart}
		}
		if cdate != nil {
			d.LatestCheckin = &checkinRef{Date: *cdate, Status: cstatus}
		}
		out = append(out, d)
	}
	return out, rows.Err()
}

func (s *Server) dropAthlete(r *request) (any, error) {
	u, err := r.coach(s.db)
	if err != nil {
		return nil, err
	}
	id, err := r.param("athleteId")
	if err != nil {
		return nil, err
	}
	tag, err := s.db.Exec(r.Context(), `delete from coach_links where coach_user_id = $1 and athlete_id = $2`, u.ID, id)
	if err != nil {
		return nil, err
	}
	if tag.RowsAffected() == 0 {
		return nil, notFound("Athlete")
	}
	return map[string]bool{"ok": true}, nil
}

// coachDisplayName is the coach's athlete display name when set, else the email's local part.
const coachNameSQL = `coalesce((select display_name from athletes where user_id = u.id limit 1), split_part(u.email, '@', 1))`

func (s *Server) previewInvite(r *request) (any, error) {
	var name string
	var exp time.Time
	err := s.db.QueryRow(r.Context(), `select `+coachNameSQL+`, i.expires_at from coach_invites i
		join users u on u.id = i.coach_user_id
		where i.code = $1 and i.used_at is null and i.expires_at > now()`, strings.ToUpper(r.PathValue("code"))).Scan(&name, &exp)
	if errors.Is(err, pgx.ErrNoRows) {
		return nil, notFound("Invite")
	}
	if err != nil {
		return nil, err
	}
	return map[string]string{"coachName": name, "expiresAt": iso(exp)}, nil
}

func (s *Server) acceptInvite(r *request) (any, error) {
	u, err := r.authed()
	if err != nil {
		return nil, err
	}
	a, err := requireAthlete(r.Context(), s.db, u.ID)
	if err != nil {
		return nil, err
	}
	code := strings.ToUpper(r.PathValue("code"))
	type result struct {
		dto     athleteCoachDto
		created bool
	}
	res, err := inTx(r.Context(), s.db, func(tx DB) (result, error) {
		var coachID string
		err := tx.QueryRow(r.Context(), `select coach_user_id from coach_invites
			where code = $1 and used_at is null and expires_at > now()`, code).Scan(&coachID)
		if errors.Is(err, pgx.ErrNoRows) {
			return result{}, notFound("Invite")
		}
		if err != nil {
			return result{}, err
		}
		if coachID == u.ID {
			return result{}, conflict("own_invite", "You cannot accept your own invite")
		}
		// Consume atomically: only one concurrent accept wins.
		err = tx.QueryRow(r.Context(), `update coach_invites set used_at = now(), used_by_athlete_id = $2
			where code = $1 and used_at is null and expires_at > now() returning coach_user_id`, code, a.ID).Scan(&coachID)
		if errors.Is(err, pgx.ErrNoRows) {
			return result{}, notFound("Invite")
		}
		if err != nil {
			return result{}, err
		}
		var res result
		var linked time.Time
		err = tx.QueryRow(r.Context(), `insert into coach_links (id, coach_user_id, athlete_id) values ($1, $2, $3)
			on conflict (coach_user_id, athlete_id) do nothing returning id, created_at`, newID(), coachID, a.ID).Scan(&res.dto.LinkID, &linked)
		if errors.Is(err, pgx.ErrNoRows) {
			err = tx.QueryRow(r.Context(), `select id, created_at from coach_links
				where coach_user_id = $1 and athlete_id = $2`, coachID, a.ID).Scan(&res.dto.LinkID, &linked)
		} else if err == nil {
			res.created = true
		}
		if err != nil {
			return result{}, err
		}
		res.dto.LinkedAt = iso(linked)
		err = tx.QueryRow(r.Context(), `select `+coachNameSQL+`, u.email from users u where u.id = $1`, coachID).
			Scan(&res.dto.CoachName, &res.dto.CoachEmail)
		return res, err
	})
	if err != nil {
		return nil, err
	}
	if res.created {
		return created{res.dto}, nil
	}
	return res.dto, nil
}

func (s *Server) athleteCoaches(r *request) (any, error) {
	a, err := r.athlete(s.db)
	if err != nil {
		return nil, err
	}
	rows, err := s.db.Query(r.Context(), `select l.id, `+coachNameSQL+`, u.email, l.created_at
		from coach_links l join users u on u.id = l.coach_user_id
		where l.athlete_id = $1 order by l.created_at, l.id`, a.ID)
	if err != nil {
		return nil, err
	}
	defer rows.Close()
	out := []athleteCoachDto{}
	for rows.Next() {
		var d athleteCoachDto
		var t time.Time
		if err := rows.Scan(&d.LinkID, &d.CoachName, &d.CoachEmail, &t); err != nil {
			return nil, err
		}
		d.LinkedAt = iso(t)
		out = append(out, d)
	}
	return out, rows.Err()
}

func (s *Server) removeCoach(r *request) (any, error) {
	a, err := r.athlete(s.db)
	if err != nil {
		return nil, err
	}
	id, err := r.param("linkId")
	if err != nil {
		return nil, err
	}
	tag, err := s.db.Exec(r.Context(), `delete from coach_links where id = $1 and athlete_id = $2`, id, a.ID)
	if err != nil {
		return nil, err
	}
	if tag.RowsAffected() == 0 {
		return nil, notFound("Coach link")
	}
	return map[string]bool{"ok": true}, nil
}
