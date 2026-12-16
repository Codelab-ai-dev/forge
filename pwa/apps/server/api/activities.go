package api

import (
	"context"
	"fmt"
	"time"

	"forge/server/domain"

	"github.com/jackc/pgx/v5"
)

// applyScheduleMutation handles calendar changes and mobility/soccer logs.
// They travel through the same offline queue as live-session changes;
// sessionId is the record id for logs and repeats the scheduled id otherwise.
func applyScheduleMutation(ctx context.Context, db DB, athleteID string, m *mutation, at time.Time) (*mutationResponse, error) {
	sc, err := ownedScheduled(ctx, db, athleteID, m.ScheduledID)
	if err != nil {
		return nil, err
	}
	switch m.Type {
	case "moveScheduled":
		err = move(ctx, db, athleteID, sc, m.Date, at)
	case "skipScheduled":
		if sc.Status != "scheduled" {
			return nil, conflict("not_pending", "Only a pending session can be skipped")
		}
		err = setScheduledStatus(ctx, db, sc.ID, "skipped")
	case "restoreScheduled":
		if sc.Status != "skipped" {
			return nil, conflict("not_skipped", "Only a skipped session can be restored")
		}
		err = setScheduledStatus(ctx, db, sc.ID, "scheduled")
	case "logMobility":
		err = logMobility(ctx, db, athleteID, sc, m, at)
	case "logSoccer":
		err = logSoccer(ctx, db, athleteID, sc, m)
	}
	if err != nil {
		return nil, err
	}
	sc, err = ownedScheduled(ctx, db, athleteID, sc.ID)
	if err != nil {
		return nil, err
	}
	return &mutationResponse{Scheduled: &sc}, nil
}

func setScheduledStatus(ctx context.Context, db DB, id, status string) error {
	_, err := db.Exec(ctx, `update scheduled_workouts set status = $1, updated_at = $2 where id = $3`, status, now(), id)
	return err
}

// move sends a pending session to any day of its program cycle.
func move(ctx context.Context, db DB, athleteID string, sc scheduledDto, date Date, at time.Time) error {
	if sc.Status != "scheduled" {
		return conflict("not_pending", "Only a pending session can be moved")
	}
	p, err := ownedProgram(ctx, db, athleteID, sc.ProgramID)
	if err != nil {
		return err
	}
	if p.StartDate == nil {
		return conflict("program_not_started", "The program has no start date")
	}
	start := string(*p.StartDate)
	end := domain.AddDays(start, p.DurationWeeks*7-1)
	if string(date) < start || string(date) > end {
		return fail("date_out_of_program", "The new date is outside the program", 422)
	}
	if date == sc.ScheduledDate {
		return nil
	}
	var rescheduledAt *time.Time
	if date != sc.OriginalDate {
		rescheduledAt = &at
	}
	_, err = db.Exec(ctx, `update scheduled_workouts set scheduled_date = $1, rescheduled_at = $2, updated_at = $3
		where id = $4`, date, rescheduledAt, now(), sc.ID)
	return err
}

func assertNewRecord(ctx context.Context, db DB, table, id string) error {
	var exists bool
	if err := db.QueryRow(ctx, `select exists (select 1 from `+table+` where id = $1)`, id).Scan(&exists); err != nil {
		return err
	}
	if exists {
		return conflict("id_conflict", "Record id already used")
	}
	return nil
}

func markCompleted(ctx context.Context, db DB, sc scheduledDto, typ string) error {
	if sc.SessionType == typ && sc.Status != "completed" {
		return setScheduledStatus(ctx, db, sc.ID, "completed")
	}
	return nil
}

// logMobility records the routine with one entry per prescribed exercise.
func logMobility(ctx context.Context, db DB, athleteID string, sc scheduledDto, m *mutation, at time.Time) error {
	if err := assertNewRecord(ctx, db, "mobility_sessions", m.SessionID); err != nil {
		return err
	}
	plan, err := planForScheduled(ctx, db, sc)
	if err != nil {
		return err
	}
	if _, err := db.Exec(ctx, `insert into mobility_sessions (id, athlete_id, scheduled_workout_id, performed_on,
		ended_at, duration_seconds, notes) values ($1, $2, $3, $4, $5, $6, $7)`, m.SessionID, athleteID, sc.ID,
		m.PerformedOn, at, m.DurationSeconds, m.Notes); err != nil {
		return err
	}
	completed := map[string]bool{}
	for _, id := range m.Completed {
		completed[id] = true
	}
	if plan != nil {
		batch := &pgx.Batch{}
		i := 0
		for _, e := range plan.Exercises {
			if !e.IsMobility {
				continue
			}
			p := e.Prescription
			volume := ""
			switch {
			case p.DurationSeconds != nil:
				volume = fmt.Sprintf("%d s", *p.DurationSeconds)
			case p.RepsMax != nil:
				volume = fmt.Sprint(*p.RepsMax)
			case p.RepsMin != nil:
				volume = fmt.Sprint(*p.RepsMin)
			}
			prescribed := fmt.Sprintf("%d × %s", p.Sets, volume)
			if p.PerSide {
				prescribed += " /lado"
			}
			done := completed[e.TemplateExerciseID]
			setsDone := 0
			if done {
				setsDone = p.Sets
			}
			batch.Queue(`insert into mobility_session_entries (id, mobility_session_id, mobility_exercise_id, name_snapshot,
				sort_order, prescribed, completed, sets_done) values ($1, $2, $3, $4, $5, $6, $7, $8)`,
				newID(), m.SessionID, e.ExerciseID, e.Name, i, prescribed, done, setsDone)
			i++
		}
		if err := sendBatch(ctx, db, batch); err != nil {
			return err
		}
	}
	return markCompleted(ctx, db, sc, "mobility")
}

func logSoccer(ctx context.Context, db DB, athleteID string, sc scheduledDto, m *mutation) error {
	if err := assertNewRecord(ctx, db, "soccer_performance_sessions", m.SessionID); err != nil {
		return err
	}
	if _, err := db.Exec(ctx, `insert into soccer_performance_sessions (id, athlete_id, scheduled_workout_id, kind,
		performed_on, duration_seconds, session_rpe, notes) values ($1, $2, $3, $4, $5, $6, $7, $8)`, m.SessionID,
		athleteID, sc.ID, m.Kind, m.PerformedOn, m.DurationSeconds, m.Rpe, m.Notes); err != nil {
		return err
	}
	return markCompleted(ctx, db, sc, "soccer")
}

type activityLoggedDto struct {
	ID              string  `json:"id"`
	Kind            string  `json:"kind"`
	SoccerKind      *string `json:"soccerKind"`
	DurationSeconds *int    `json:"durationSeconds"`
	SessionRpe      *int    `json:"sessionRpe"`
	PerformedOn     Date    `json:"performedOn"`
}

// activityLogged lists mobility and soccer work recorded for a scheduled day.
func (s *Server) activityLogged(r *request) (any, error) {
	a, err := r.athlete(s.db)
	if err != nil {
		return nil, err
	}
	id, err := r.param("id")
	if err != nil {
		return nil, err
	}
	ctx := r.Context()
	if _, err := ownedScheduled(ctx, s.db, a.ID, id); err != nil {
		return nil, err
	}
	rows, err := s.db.Query(ctx, `select id, 'mobility', null::text, duration_seconds, null::int, performed_on
		from mobility_sessions where athlete_id = $1 and scheduled_workout_id = $2 order by created_at`, a.ID, id)
	mobility, err := collect(rows, err, scanActivity)
	if err != nil {
		return nil, err
	}
	rows, err = s.db.Query(ctx, `select id, 'soccer', kind, duration_seconds, session_rpe, performed_on
		from soccer_performance_sessions where athlete_id = $1 and scheduled_workout_id = $2 order by created_at`, a.ID, id)
	soccer, err := collect(rows, err, scanActivity)
	if err != nil {
		return nil, err
	}
	return append(mobility, soccer...), nil
}

func scanActivity(row pgx.Row) (activityLoggedDto, error) {
	var d activityLoggedDto
	return d, row.Scan(&d.ID, &d.Kind, &d.SoccerKind, &d.DurationSeconds, &d.SessionRpe, &d.PerformedOn)
}
