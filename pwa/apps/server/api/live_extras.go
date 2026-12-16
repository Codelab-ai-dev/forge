package api

import (
	"context"
	"errors"

	"github.com/jackc/pgx/v5"
)

type previousSet struct {
	Weight *float64 `json:"weight"`
	Unit   string   `json:"unit"`
	Reps   *int     `json:"reps"`
	Rir    *int     `json:"rir"`
}

// previousPerformance is the last earlier session where an exercise was done.
type previousPerformance struct {
	SessionID     string        `json:"sessionId"`
	PerformedOn   Date          `json:"performedOn"`
	TargetSets    *int          `json:"targetSets"`
	TargetRepsMin *int          `json:"targetRepsMin"`
	TargetRepsMax *int          `json:"targetRepsMax"`
	TargetRirMin  *int          `json:"targetRirMin"`
	TargetRirMax  *int          `json:"targetRirMax"`
	Sets          []previousSet `json:"sets"`
}

// loadPrevious finds, for each row of the session, the athlete's latest
// earlier non-cancelled session with a completed set of the same exercise,
// keyed by the row id. Two queries serve all rows.
func loadPrevious(ctx context.Context, db DB, s *workoutSession, rows []sessionExerciseRow) (map[string]*previousPerformance, error) {
	out := map[string]*previousPerformance{}
	if len(rows) == 0 {
		return out, nil
	}
	exerciseIDs := make([]string, len(rows))
	for i, r := range rows {
		exerciseIDs[i] = r.ExerciseID
	}
	type found struct {
		rowID string
		perf  *previousPerformance
	}
	byExercise := map[string]found{}
	res, err := db.Query(ctx, `select distinct on (e.exercise_id) e.exercise_id, e.id, ws.id, ws.performed_on,
		e.target_sets, e.target_reps_min, e.target_reps_max, e.target_rir_min, e.target_rir_max
		from workout_session_exercises e
		join workout_sessions ws on ws.id = e.session_id
		where ws.athlete_id = $1 and ws.id <> $2 and ws.status <> 'cancelled'
		and (ws.performed_on, ws.started_at) < ((select performed_on from workout_sessions where id = $2),
			(select started_at from workout_sessions where id = $2))
		and e.exercise_id = any($3)
		and exists (select 1 from workout_sets st where st.session_exercise_id = e.id and st.status = 'completed')
		order by e.exercise_id, ws.performed_on desc, ws.started_at desc, e.sort_order`, s.athleteID, s.dto.ID, exerciseIDs)
	if err != nil {
		return nil, err
	}
	var exID, rowID string
	var p previousPerformance
	if _, err := pgx.ForEachRow(res, []any{&exID, &rowID, &p.SessionID, &p.PerformedOn, &p.TargetSets, &p.TargetRepsMin,
		&p.TargetRepsMax, &p.TargetRirMin, &p.TargetRirMax}, func() error {
		c := p
		c.Sets = []previousSet{}
		byExercise[exID] = found{rowID, &c}
		return nil
	}); err != nil {
		return nil, err
	}
	if len(byExercise) == 0 {
		return out, nil
	}
	rowIDs := make([]string, 0, len(byExercise))
	byRow := map[string]*previousPerformance{}
	for _, f := range byExercise {
		rowIDs = append(rowIDs, f.rowID)
		byRow[f.rowID] = f.perf
	}
	res, err = db.Query(ctx, `select session_exercise_id, weight, unit, reps, rir from workout_sets
		where session_exercise_id = any($1) and status = 'completed' order by session_exercise_id, set_number`, rowIDs)
	if err != nil {
		return nil, err
	}
	var st previousSet
	if _, err := pgx.ForEachRow(res, []any{&rowID, &st.Weight, &st.Unit, &st.Reps, &st.Rir}, func() error {
		byRow[rowID].Sets = append(byRow[rowID].Sets, st)
		return nil
	}); err != nil {
		return nil, err
	}
	for _, r := range rows {
		if f, ok := byExercise[r.ExerciseID]; ok {
			out[r.ID] = f.perf
		}
	}
	return out, nil
}

// setNote stores (or clears) the note of a set of the session, open or closed.
func setNote(ctx context.Context, db DB, s *workoutSession, setID string, notes *string) error {
	tag, err := db.Exec(ctx, `update workout_sets set notes = $3, updated_at = $4 where id = $1
		and session_exercise_id in (select id from workout_session_exercises where session_id = $2)`,
		setID, s.dto.ID, blankToNull(notes), now())
	if err != nil {
		return err
	}
	if tag.RowsAffected() == 0 {
		return notFound("Set")
	}
	return nil
}

// substituteExercise swaps the exercise of a row before any of its sets is
// done. The row remembers the prescribed exercise; choosing it again undoes
// the swap. Planned sets are kept.
func substituteExercise(ctx context.Context, db DB, s *workoutSession, rowID, exerciseID string) error {
	if err := assertOpen(s); err != nil {
		return err
	}
	var current string
	var prescribed *string
	err := db.QueryRow(ctx, `select exercise_id, substituted_exercise_id from workout_session_exercises
		where id = $1 and session_id = $2`, rowID, s.dto.ID).Scan(&current, &prescribed)
	if errors.Is(err, pgx.ErrNoRows) {
		return notFound("Session exercise")
	}
	if err != nil {
		return err
	}
	var recorded bool
	if err := db.QueryRow(ctx, `select exists (select 1 from workout_sets where session_exercise_id = $1
		and status = 'completed')`, rowID).Scan(&recorded); err != nil {
		return err
	}
	if recorded {
		return conflict("sets_recorded", "The exercise already has completed sets")
	}
	var name, loadType string
	var unilateral bool
	err = db.QueryRow(ctx, `select name, load_type, is_unilateral from exercises where id = $1 and archived_at is null
		and (owner_user_id is null or owner_user_id = (select user_id from athletes where id = $2))`,
		exerciseID, s.athleteID).Scan(&name, &loadType, &unilateral)
	if errors.Is(err, pgx.ErrNoRows) {
		return notFound("Exercise")
	}
	if err != nil {
		return err
	}
	original := current
	if prescribed != nil {
		original = *prescribed
	}
	var substituted *string
	if exerciseID != original {
		substituted = &original
	}
	_, err = db.Exec(ctx, `update workout_session_exercises set exercise_id = $2, name_snapshot = $3, load_type = $4,
		is_unilateral = $5, substituted_exercise_id = $6, updated_at = $7 where id = $1`,
		rowID, exerciseID, name, loadType, unilateral, substituted, now())
	return err
}
