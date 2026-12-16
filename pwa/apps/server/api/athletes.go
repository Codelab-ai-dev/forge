package api

import (
	"context"
	"errors"
	"net/http"
	"strings"
	"time"

	"forge/server/domain"

	"github.com/jackc/pgx/v5"
)

type athleteDto struct {
	ID              string   `json:"id"`
	DisplayName     string   `json:"displayName"`
	BirthYear       *int     `json:"birthYear"`
	HeightCm        *float64 `json:"heightCm"`
	ExperienceLevel string   `json:"experienceLevel"`
	ExperienceNotes *string  `json:"experienceNotes"`
	GymDaysPerWeek  int      `json:"gymDaysPerWeek"`
	CardioBaseline  string   `json:"cardioBaseline"`
	CurrentSport    *string  `json:"currentSport"`
	InjuryNotes     *string  `json:"injuryNotes"`
	Goals           []string `json:"goals"`
	PreferredUnit   string   `json:"preferredUnit"`
	CreatedAt       string   `json:"createdAt"`
	UpdatedAt       string   `json:"updatedAt"`
}

const athleteColumns = `id, display_name, birth_year, height_cm, experience_level, experience_notes, gym_days_per_week,
	cardio_baseline, current_sport, injury_notes, goals, preferred_unit, created_at, updated_at`

func scanAthlete(row pgx.Row) (*athleteDto, error) {
	var a athleteDto
	var createdAt, updatedAt time.Time
	err := row.Scan(&a.ID, &a.DisplayName, &a.BirthYear, &a.HeightCm, &a.ExperienceLevel, &a.ExperienceNotes,
		&a.GymDaysPerWeek, &a.CardioBaseline, &a.CurrentSport, &a.InjuryNotes, &a.Goals, &a.PreferredUnit,
		&createdAt, &updatedAt)
	if errors.Is(err, pgx.ErrNoRows) {
		return nil, nil
	}
	if err != nil {
		return nil, err
	}
	if a.Goals == nil {
		a.Goals = []string{}
	}
	a.CreatedAt, a.UpdatedAt = iso(createdAt), iso(updatedAt)
	return &a, nil
}

func athleteForUser(ctx context.Context, db DB, userID string) (*athleteDto, error) {
	return scanAthlete(db.QueryRow(ctx, `select `+athleteColumns+` from athletes where user_id = $1 limit 1`, userID))
}

// requireAthlete is the user's athlete; endpoints other than onboarding need one.
func requireAthlete(ctx context.Context, db DB, userID string) (*athleteDto, error) {
	a, err := athleteForUser(ctx, db, userID)
	if err == nil && a == nil {
		err = conflict("onboarding_required", "Complete onboarding first")
	}
	return a, err
}

func (r *request) athlete(db DB) (*athleteDto, error) {
	u, err := r.authed()
	if err != nil {
		return nil, err
	}
	if h := r.Header.Get("X-Forge-Athlete"); h != "" {
		return r.readAs(db, u, h)
	}
	return requireAthlete(r.Context(), db, u.ID)
}

// readAs serves a linked coach reading an athlete's data (GET/HEAD only).
func (r *request) readAs(db DB, u *user, athleteID string) (*athleteDto, error) {
	if r.Method != http.MethodGet && r.Method != http.MethodHead {
		return nil, fail("coach_read_only", "Coaches cannot change an athlete's data", 403)
	}
	athleteID = strings.ToLower(athleteID)
	if !isUUID(athleteID) {
		return nil, invalid("X-Forge-Athlete must be a uuid")
	}
	if !u.IsCoach {
		return nil, notFound("Athlete")
	}
	linked, err := coachLinked(r.Context(), db, u.ID, athleteID)
	if err != nil {
		return nil, err
	}
	if !linked {
		return nil, notFound("Athlete")
	}
	a, err := scanAthlete(db.QueryRow(r.Context(), `select `+athleteColumns+` from athletes where id = $1`, athleteID))
	if err == nil && a == nil {
		err = notFound("Athlete")
	}
	return a, err
}

type profileInput struct {
	DisplayName     string
	BirthYear       *int
	HeightCm        *float64
	ExperienceLevel string
	ExperienceNotes *string
	GymDaysPerWeek  int
	CardioBaseline  string
	CurrentSport    *string
	InjuryNotes     *string
	Goals           []string
	PreferredUnit   string
}

func parseProfile(f *fields) profileInput {
	year := time.Now().Year()
	var p profileInput
	p.DisplayName = strings.TrimSpace(f.str("displayName", 0, 0))
	if n := len([]rune(p.DisplayName)); len(*f.errs) == 0 && (n < 1 || n > 80) {
		f.fail("displayName", "Expected 1 to 80 characters")
	}
	p.BirthYear = f.nullableInt("birthYear", year-100, year-10)
	p.HeightCm = f.nullableNum("heightCm", 100, 250, false)
	p.ExperienceLevel = f.enum("experienceLevel", domain.Enums.ExperienceLevels)
	p.ExperienceNotes = f.nullableStr("experienceNotes", 500)
	p.GymDaysPerWeek = f.integer("gymDaysPerWeek", 1, 7)
	p.CardioBaseline = f.enum("cardioBaseline", domain.Enums.CardioBaselines)
	p.CurrentSport = f.nullableStr("currentSport", 200)
	p.InjuryNotes = f.nullableStr("injuryNotes", 1000)
	p.Goals = f.strArray("goals", 20, 40)
	p.PreferredUnit = f.enum("preferredUnit", domain.Enums.WeightUnits)
	return p
}

func blankToNull(s *string) *string {
	if s == nil || strings.TrimSpace(*s) == "" {
		return nil
	}
	t := strings.TrimSpace(*s)
	return &t
}

func profileArgs(p profileInput) []any {
	return []any{p.DisplayName, p.BirthYear, p.HeightCm, p.ExperienceLevel, blankToNull(p.ExperienceNotes),
		p.GymDaysPerWeek, p.CardioBaseline, blankToNull(p.CurrentSport), blankToNull(p.InjuryNotes), p.Goals, p.PreferredUnit}
}

func createAthlete(ctx context.Context, db DB, userID string, p profileInput, weightKg *float64, today Date) (*athleteDto, error) {
	if a, err := athleteForUser(ctx, db, userID); err != nil || a != nil {
		if err == nil {
			err = conflict("athlete_exists", "This account already has a profile")
		}
		return nil, err
	}
	args := append([]any{newID(), userID}, profileArgs(p)...)
	a, err := scanAthlete(db.QueryRow(ctx, `insert into athletes (id, user_id, display_name, birth_year, height_cm,
		experience_level, experience_notes, gym_days_per_week, cardio_baseline, current_sport, injury_notes, goals,
		preferred_unit) values ($1, $2, $3, $4, $5, $6, $7, $8, $9, $10, $11, $12, $13) returning `+athleteColumns, args...))
	if err != nil {
		return nil, err
	}
	if weightKg != nil {
		if _, err := db.Exec(ctx, `insert into athlete_measurements (id, athlete_id, measured_on, weight_kg)
			values ($1, $2, $3, $4)`, newID(), a.ID, today, *weightKg); err != nil {
			return nil, err
		}
	}
	return a, nil
}

func (s *Server) onboarding(r *request) (any, error) {
	u, err := r.authed()
	if err != nil {
		return nil, err
	}
	f, err := r.body()
	if err != nil {
		return nil, err
	}
	var p profileInput
	if pf := f.obj("profile", false); pf != nil {
		p = parseProfile(pf)
	}
	weight := f.nullableNum("initialWeightKg", 30, 300, false)
	today := f.date("today")
	prog := f.obj("program", true)
	var key string
	var start Date
	if prog != nil {
		key = prog.str("blueprintKey", 0, 80)
		start = prog.date("start")
	}
	if err := f.done(); err != nil {
		return nil, err
	}
	var bp domain.ProgramBlueprint
	if prog != nil {
		var ok bool
		if bp, ok = domain.Blueprint(key); !ok {
			return nil, fail("unknown_program", "Unknown program", 400)
		}
	}
	a, err := inTx(r.Context(), s.db, func(tx DB) (*athleteDto, error) {
		a, err := createAthlete(r.Context(), tx, u.ID, p, weight, today)
		if err != nil {
			return nil, err
		}
		if prog != nil {
			id, err := importBlueprint(r.Context(), tx, bp, a.ID)
			if err != nil {
				return nil, err
			}
			if err := activateProgram(r.Context(), tx, a.ID, id, start); err != nil {
				return nil, err
			}
		}
		return a, nil
	})
	if err != nil {
		return nil, err
	}
	return created{meResponse{User: *u, Athlete: a}}, nil
}

func (s *Server) updateAthlete(r *request) (any, error) {
	a, err := r.athlete(s.db)
	if err != nil {
		return nil, err
	}
	f, err := r.body()
	if err != nil {
		return nil, err
	}
	p := parseProfile(f)
	if err := f.done(); err != nil {
		return nil, err
	}
	args := append(profileArgs(p), now(), a.ID)
	return scanAthlete(s.db.QueryRow(r.Context(), `update athletes set display_name = $1, birth_year = $2, height_cm = $3,
		experience_level = $4, experience_notes = $5, gym_days_per_week = $6, cardio_baseline = $7, current_sport = $8,
		injury_notes = $9, goals = $10, preferred_unit = $11, updated_at = $12 where id = $13 returning `+athleteColumns, args...))
}

type measurementDto struct {
	ID         string   `json:"id"`
	MeasuredOn Date     `json:"measuredOn"`
	WeightKg   *float64 `json:"weightKg"`
}

func (s *Server) latestWeight(r *request) (any, error) {
	a, err := r.athlete(s.db)
	if err != nil {
		return nil, err
	}
	var m measurementDto
	err = s.db.QueryRow(r.Context(), `select id, measured_on, weight_kg from athlete_measurements
		where athlete_id = $1 and weight_kg is not null order by measured_on desc, created_at desc limit 1`, a.ID).
		Scan(&m.ID, &m.MeasuredOn, &m.WeightKg)
	if errors.Is(err, pgx.ErrNoRows) {
		return nil, nil
	}
	if err != nil {
		return nil, err
	}
	return m, nil
}
