package api

import (
	"errors"
	"strings"
	"time"

	"forge/server/domain"

	"github.com/jackc/pgx/v5"
)

type checkinDto struct {
	ID                       string   `json:"id"`
	Date                     Date     `json:"date"`
	SleepHours               *float64 `json:"sleepHours"`
	SleepQuality             *int     `json:"sleepQuality"`
	Energy                   *int     `json:"energy"`
	Fatigue                  *int     `json:"fatigue"`
	Soreness                 *int     `json:"soreness"`
	Stress                   *int     `json:"stress"`
	JointDiscomfort          bool     `json:"jointDiscomfort"`
	DiscomfortLocations      []string `json:"discomfortLocations"`
	DiscomfortAltersMovement bool     `json:"discomfortAltersMovement"`
	Comments                 *string  `json:"comments"`
	AssessedStatus           string   `json:"assessedStatus"`
	AssessmentReasons        []string `json:"assessmentReasons"`
	Decision                 *string  `json:"decision"`
	DecisionNote             *string  `json:"decisionNote"`
	UpdatedAt                string   `json:"updatedAt"`
}

const checkinColumns = `id, date, sleep_hours, sleep_quality, energy, fatigue, soreness, stress, joint_discomfort,
	discomfort_locations, discomfort_alters_movement, comments, coalesce(assessed_status, 'normal'), assessment_reasons,
	decision, decision_note, updated_at`

func scanCheckin(row pgx.Row) (*checkinDto, error) {
	var c checkinDto
	var updatedAt time.Time
	err := row.Scan(&c.ID, &c.Date, &c.SleepHours, &c.SleepQuality, &c.Energy, &c.Fatigue, &c.Soreness, &c.Stress,
		&c.JointDiscomfort, &c.DiscomfortLocations, &c.DiscomfortAltersMovement, &c.Comments, &c.AssessedStatus,
		&c.AssessmentReasons, &c.Decision, &c.DecisionNote, &updatedAt)
	if errors.Is(err, pgx.ErrNoRows) {
		return nil, nil
	}
	if err != nil {
		return nil, err
	}
	c.DiscomfortLocations, c.AssessmentReasons = nonNil(c.DiscomfortLocations), nonNil(c.AssessmentReasons)
	c.UpdatedAt = iso(updatedAt)
	return &c, nil
}

// listCheckins are the check-ins of a date range, newest first (default: from 30 days ago).
func (s *Server) listCheckins(r *request) (any, error) {
	a, err := r.athlete(s.db)
	if err != nil {
		return nil, err
	}
	from, err := queryDate(r, "from")
	if err != nil {
		return nil, err
	}
	to, err := queryDate(r, "to")
	if err != nil {
		return nil, err
	}
	if from == "" {
		from = Date(domain.AddDays(domain.FormatDate(now()), -30))
	}
	var toArg any
	if to != "" {
		toArg = to
	}
	rows, err := s.db.Query(r.Context(), `select `+checkinColumns+` from recovery_checkins
		where athlete_id = $1 and date >= $2::date and ($3::date is null or date <= $3::date)
		order by date desc`, a.ID, from, toArg)
	return collect(rows, err, func(row pgx.Row) (checkinDto, error) {
		c, err := scanCheckin(row)
		if c == nil {
			return checkinDto{}, err
		}
		return *c, err
	})
}

func (s *Server) getCheckin(r *request) (any, error) {
	a, err := r.athlete(s.db)
	if err != nil {
		return nil, err
	}
	date, err := pathDate(r, "date")
	if err != nil {
		return nil, err
	}
	c, err := scanCheckin(s.db.QueryRow(r.Context(), `select `+checkinColumns+` from recovery_checkins
		where athlete_id = $1 and date = $2`, a.ID, date))
	if err != nil || c == nil {
		return nil, err // null body without a check-in
	}
	return c, nil
}

type checkinInput struct {
	domain.RecoveryAnswers
	Locations []string
	Comments  *string
}

func parseCheckin(f *fields) checkinInput {
	var in checkinInput
	if h := f.nullableNum("sleepHours", 0, 24, false); h != nil {
		v := domain.Round1(*h)
		in.SleepHours = &v
	}
	in.SleepQuality = f.nullableInt("sleepQuality", 1, 5)
	in.Energy = f.nullableInt("energy", 1, 5)
	in.Fatigue = f.nullableInt("fatigue", 1, 5)
	in.Soreness = f.nullableInt("soreness", 0, 10)
	in.Stress = f.nullableInt("stress", 1, 5)
	in.JointDiscomfort = f.boolean("jointDiscomfort")
	in.Locations = []string{}
	for _, l := range f.strArray("discomfortLocations", 10, 40) {
		if l = strings.TrimSpace(l); l != "" {
			in.Locations = append(in.Locations, l)
		}
	}
	in.DiscomfortAltersMovement = f.boolean("discomfortAltersMovement")
	in.Comments = blankToNull(f.nullableStr("comments", 1000))
	return in
}

// putCheckin stores the check-in of a day, replacing an earlier one. The
// athlete's decision is kept unless the assessment changed.
func (s *Server) putCheckin(r *request) (any, error) {
	a, err := r.athlete(s.db)
	if err != nil {
		return nil, err
	}
	date, err := pathDate(r, "date")
	if err != nil {
		return nil, err
	}
	f, err := r.body()
	if err != nil {
		return nil, err
	}
	in := parseCheckin(f)
	if err := f.done(); err != nil {
		return nil, err
	}
	status, reasons := domain.AssessRecovery(in.RecoveryAnswers)
	return scanCheckin(s.db.QueryRow(r.Context(), `insert into recovery_checkins (id, athlete_id, date, sleep_hours,
		sleep_quality, energy, fatigue, soreness, stress, joint_discomfort, discomfort_locations,
		discomfort_alters_movement, comments, assessed_status, assessment_reasons)
		values ($1, $2, $3, $4, $5, $6, $7, $8, $9, $10, $11, $12, $13, $14, $15)
		on conflict (athlete_id, date) do update set sleep_hours = excluded.sleep_hours,
			sleep_quality = excluded.sleep_quality, energy = excluded.energy, fatigue = excluded.fatigue,
			soreness = excluded.soreness, stress = excluded.stress, joint_discomfort = excluded.joint_discomfort,
			discomfort_locations = excluded.discomfort_locations,
			discomfort_alters_movement = excluded.discomfort_alters_movement, comments = excluded.comments,
			decision = case when recovery_checkins.assessed_status = excluded.assessed_status
				then recovery_checkins.decision end,
			decision_note = case when recovery_checkins.assessed_status = excluded.assessed_status
				then recovery_checkins.decision_note end,
			assessed_status = excluded.assessed_status, assessment_reasons = excluded.assessment_reasons,
			updated_at = $16, edited_at = $16
		returning `+checkinColumns, newID(), a.ID, date, in.SleepHours, in.SleepQuality, in.Energy, in.Fatigue,
		in.Soreness, in.Stress, in.JointDiscomfort, in.Locations, in.DiscomfortAltersMovement, in.Comments, status,
		reasons, now()))
}

// checkinDecision records what the athlete did with the suggestion.
func (s *Server) checkinDecision(r *request) (any, error) {
	a, err := r.athlete(s.db)
	if err != nil {
		return nil, err
	}
	date, err := pathDate(r, "date")
	if err != nil {
		return nil, err
	}
	f, err := r.body()
	if err != nil {
		return nil, err
	}
	decision := f.enum("decision", domain.Enums.RecoveryDecisions)
	note := blankToNull(f.nullableStr("note", 500))
	if err := f.done(); err != nil {
		return nil, err
	}
	c, err := scanCheckin(s.db.QueryRow(r.Context(), `update recovery_checkins set decision = $3, decision_note = $4,
		updated_at = $5 where athlete_id = $1 and date = $2 returning `+checkinColumns, a.ID, date, decision, note, now()))
	if err == nil && c == nil {
		err = notFound("Check-in")
	}
	return c, err
}
