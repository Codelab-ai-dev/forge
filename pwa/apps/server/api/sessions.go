package api

import (
	"context"
	"encoding/json"
	"errors"
	"fmt"
	"time"

	"forge/server/domain"

	"github.com/jackc/pgx/v5"
)

type sessionDto struct {
	ID                         string  `json:"id"`
	ScheduledWorkoutID         *string `json:"scheduledWorkoutId"`
	NameSnapshot               string  `json:"nameSnapshot"`
	SessionType                string  `json:"sessionType"`
	WeekNumber                 *int    `json:"weekNumber"`
	PerformedOn                Date    `json:"performedOn"`
	Status                     string  `json:"status"`
	StartedAt                  string  `json:"startedAt"`
	EndedAt                    *string `json:"endedAt"`
	PausedAt                   *string `json:"pausedAt"`
	PausedTotalSeconds         int     `json:"pausedTotalSeconds"`
	RestEndsAt                 *string `json:"restEndsAt"`
	RestPausedRemainingSeconds *int    `json:"restPausedRemainingSeconds"`
	Notes                      *string `json:"notes"`
}

// workoutSession is a row of workout_sessions with its instants as times.
type workoutSession struct {
	dto                  sessionDto
	athleteID            string
	startedAt            time.Time
	pausedAt, restEndsAt *time.Time
}

const sessionColumns = `id, athlete_id, scheduled_workout_id, name_snapshot, session_type, week_number, performed_on,
	status, started_at, ended_at, paused_at, paused_total_seconds, rest_ends_at, rest_paused_remaining_seconds, notes`

func scanSession(row pgx.Row) (*workoutSession, error) {
	var s workoutSession
	d := &s.dto
	var endedAt *time.Time
	err := row.Scan(&d.ID, &s.athleteID, &d.ScheduledWorkoutID, &d.NameSnapshot, &d.SessionType, &d.WeekNumber,
		&d.PerformedOn, &d.Status, &s.startedAt, &endedAt, &s.pausedAt, &d.PausedTotalSeconds, &s.restEndsAt,
		&d.RestPausedRemainingSeconds, &d.Notes)
	if errors.Is(err, pgx.ErrNoRows) {
		return nil, nil
	}
	if err != nil {
		return nil, err
	}
	d.StartedAt, d.EndedAt, d.PausedAt, d.RestEndsAt = iso(s.startedAt), isoPtr(endedAt), isoPtr(s.pausedAt), isoPtr(s.restEndsAt)
	return &s, nil
}

func (s *workoutSession) open() bool { return s.dto.Status == "inProgress" || s.dto.Status == "paused" }

func ownedSession(ctx context.Context, db DB, athleteID, id string) (*workoutSession, error) {
	s, err := scanSession(db.QueryRow(ctx, `select `+sessionColumns+` from workout_sessions where id = $1 and athlete_id = $2`,
		id, athleteID))
	if err == nil && s == nil {
		err = notFound("Session")
	}
	return s, err
}

// openSession is the unfinished session of a type for a scheduled workout, if any.
func openSession(ctx context.Context, db DB, athleteID, scheduledID, typ string) (*workoutSession, error) {
	return scanSession(db.QueryRow(ctx, `select `+sessionColumns+` from workout_sessions where athlete_id = $1
		and scheduled_workout_id = $2 and session_type = $3 and status in ('inProgress', 'paused')
		order by started_at desc limit 1`, athleteID, scheduledID, typ))
}

// markScheduled updates the scheduled workout only when the session is its main activity.
func markScheduled(ctx context.Context, db DB, sc scheduledDto, typ, status string) error {
	if sc.SessionType != typ {
		return nil
	}
	_, err := db.Exec(ctx, `update scheduled_workouts set status = $1, updated_at = $2 where id = $3`, status, now(), sc.ID)
	return err
}

type strengthIDs struct {
	sessionID   string
	exerciseIDs []string
	setIDs      [][]string
}

// startStrength resumes the open strength session of a day or starts one,
// snapshotting this week's prescription as planned sets.
func startStrength(ctx context.Context, db DB, athleteID, scheduledID string, at time.Time, performedOn Date, ids *strengthIDs) (string, error) {
	return inTx(ctx, db, func(tx DB) (string, error) {
		sc, err := ownedScheduled(ctx, tx, athleteID, scheduledID)
		if err != nil {
			return "", err
		}
		if existing, err := openSession(ctx, tx, athleteID, scheduledID, "strength"); err != nil || existing != nil {
			if existing != nil {
				return existing.dto.ID, nil
			}
			return "", err
		}
		sessionID := newID()
		if ids != nil {
			var taken bool
			if err := tx.QueryRow(ctx, `select exists (select 1 from workout_sessions where id = $1)`, ids.sessionID).Scan(&taken); err != nil {
				return "", err
			}
			if taken {
				return "", conflict("id_conflict", "Session id already used")
			}
			sessionID = ids.sessionID
		}
		plan, err := planForScheduled(ctx, tx, sc)
		if err != nil {
			return "", err
		}
		if plan == nil {
			return "", fail("template_missing", "Session template not available", 404)
		}
		var unit string
		if err := tx.QueryRow(ctx, `select preferred_unit from athletes where id = $1`, athleteID).Scan(&unit); err != nil {
			return "", err
		}
		if _, err := tx.Exec(ctx, `insert into workout_sessions (id, athlete_id, scheduled_workout_id, program_id,
			name_snapshot, session_type, week_number, performed_on, status, started_at)
			values ($1, $2, $3, $4, $5, 'strength', $6, $7, 'inProgress', $8)`, sessionID, athleteID, scheduledID,
			sc.ProgramID, sc.NameSnapshot, sc.WeekNumber, performedOn, at); err != nil {
			return "", err
		}

		// Mobility items live in their own tables and are not logged here.
		var planned []domain.PlannedExercise
		for _, e := range plan.Exercises {
			if !e.IsMobility {
				planned = append(planned, e)
			}
		}
		// Client ids are used only when they match the plan the server resolves.
		clientIDs := ids != nil && len(ids.exerciseIDs) == len(planned)
		for i, e := range planned {
			if clientIDs && (i >= len(ids.setIDs) || len(ids.setIDs[i]) != e.Prescription.Sets) {
				clientIDs = false
			}
		}
		for i, e := range planned {
			p := e.Prescription
			rowID := newID()
			if clientIDs {
				rowID = ids.exerciseIDs[i]
			}
			loadType := "bodyweight"
			if e.LoadType != nil {
				loadType = *e.LoadType
			}
			if _, err := tx.Exec(ctx, `insert into workout_session_exercises (id, session_id, exercise_id, name_snapshot,
				load_type, is_unilateral, role, sort_order, target_sets, target_reps_min, target_reps_max, target_rir_min,
				target_rir_max, target_rest_seconds, notes)
				select $1, $2, $3, $4, $5, coalesce((select is_unilateral from exercises where id = $3), false),
				$6, $7, $8, $9, $10, $11, $12, $13, $14`, rowID, sessionID, e.ExerciseID, e.Name, loadType, e.Role, i,
				p.Sets, p.RepsMin, p.RepsMax, p.RirMin, p.RirMax, p.RestSeconds, e.Notes); err != nil {
				return "", err
			}
			target := p.RepsMax
			if target == nil {
				target = p.RepsMin
			}
			batch := &pgx.Batch{}
			for n := range p.Sets {
				setID := newID()
				if clientIDs {
					setID = ids.setIDs[i][n]
				}
				batch.Queue(`insert into workout_sets (id, session_exercise_id, set_number, set_type, status, unit,
					target_reps, duration_seconds, distance_meters, per_side, rest_target_seconds)
					values ($1, $2, $3, 'working', 'planned', $4, $5, $6, $7, $8, $9)`, setID, rowID, n+1, unit, target,
					p.DurationSeconds, p.DistanceMeters, p.PerSide, p.RestSeconds)
			}
			if err := sendBatch(ctx, tx, batch); err != nil {
				return "", err
			}
		}
		if err := markScheduled(ctx, tx, sc, "strength", "inProgress"); err != nil {
			return "", err
		}
		return sessionID, nil
	})
}

// ── Live view ───────────────────────────────────────────────────────────────

type sessionExerciseRow struct {
	ID                string  `json:"id"`
	ExerciseID        string  `json:"exerciseId"`
	NameSnapshot      string  `json:"nameSnapshot"`
	LoadType          string  `json:"loadType"`
	IsUnilateral      bool    `json:"isUnilateral"`
	Role              *string `json:"role"`
	SortOrder         int     `json:"sortOrder"`
	TargetSets        *int    `json:"targetSets"`
	TargetRepsMin     *int    `json:"targetRepsMin"`
	TargetRepsMax     *int    `json:"targetRepsMax"`
	TargetRirMin      *int    `json:"targetRirMin"`
	TargetRirMax      *int    `json:"targetRirMax"`
	TargetRestSeconds *int    `json:"targetRestSeconds"`
	Notes             *string `json:"notes"`
	// SubstitutedExerciseID is the prescribed exercise when the row was swapped.
	SubstitutedExerciseID *string `json:"substitutedExerciseId"`
}

type setDto struct {
	ID                string   `json:"id"`
	SessionExerciseID string   `json:"sessionExerciseId"`
	SetNumber         int      `json:"setNumber"`
	SetType           string   `json:"setType"`
	Status            string   `json:"status"`
	Weight            *float64 `json:"weight"`
	Unit              string   `json:"unit"`
	TargetReps        *int     `json:"targetReps"`
	Reps              *int     `json:"reps"`
	DurationSeconds   *int     `json:"durationSeconds"`
	DistanceMeters    *int     `json:"distanceMeters"`
	PerSide           bool     `json:"perSide"`
	RestTargetSeconds *int     `json:"restTargetSeconds"`
	CompletedAt       *string  `json:"completedAt"`
	Rir               *int     `json:"rir"`
	Notes             *string  `json:"notes"`
}

type liveExercise struct {
	Row          sessionExerciseRow   `json:"row"`
	Sets         []setDto             `json:"sets"`
	LastWeight   *float64             `json:"lastWeight"`
	LastUnit     *string              `json:"lastUnit"`
	Previous     *previousPerformance `json:"previous"`
	IsDeloadWeek bool                 `json:"isDeloadWeek"`
}

const exerciseRowColumns = `id, exercise_id, name_snapshot, load_type, is_unilateral, role, sort_order, target_sets,
	target_reps_min, target_reps_max, target_rir_min, target_rir_max, target_rest_seconds, notes, substituted_exercise_id`

func scanExerciseRow(row pgx.Row) (sessionExerciseRow, error) {
	var r sessionExerciseRow
	return r, row.Scan(&r.ID, &r.ExerciseID, &r.NameSnapshot, &r.LoadType, &r.IsUnilateral, &r.Role, &r.SortOrder,
		&r.TargetSets, &r.TargetRepsMin, &r.TargetRepsMax, &r.TargetRirMin, &r.TargetRirMax, &r.TargetRestSeconds, &r.Notes, &r.SubstitutedExerciseID)
}

const setColumns = `id, session_exercise_id, set_number, set_type, status, weight, unit, target_reps, reps,
	duration_seconds, distance_meters, per_side, rest_target_seconds, completed_at, rir, notes`

func scanSet(row pgx.Row) (setDto, error) {
	var s setDto
	var completedAt *time.Time
	err := row.Scan(&s.ID, &s.SessionExerciseID, &s.SetNumber, &s.SetType, &s.Status, &s.Weight, &s.Unit, &s.TargetReps,
		&s.Reps, &s.DurationSeconds, &s.DistanceMeters, &s.PerSide, &s.RestTargetSeconds, &completedAt, &s.Rir, &s.Notes)
	s.CompletedAt = isoPtr(completedAt)
	return s, err
}

func loadLive(ctx context.Context, db DB, athleteID, sessionID string) (any, error) {
	s, err := ownedSession(ctx, db, athleteID, sessionID)
	if err != nil {
		return nil, err
	}
	rows, err := db.Query(ctx, `select `+exerciseRowColumns+` from workout_session_exercises
		where session_id = $1 order by sort_order`, sessionID)
	exercises, err := collect(rows, err, scanExerciseRow)
	if err != nil {
		return nil, err
	}
	rows, err = db.Query(ctx, `select `+setColumns+` from workout_sets where session_exercise_id in
		(select id from workout_session_exercises where session_id = $1) order by set_number`, sessionID)
	sets, err := collect(rows, err, scanSet)
	if err != nil {
		return nil, err
	}
	// Load of the most recent completed set of each exercise in an earlier session.
	type last struct {
		weight float64
		unit   string
	}
	lastByExercise := map[string]last{}
	rows, err = db.Query(ctx, `select distinct on (e.exercise_id) e.exercise_id, st.weight, st.unit
		from workout_sets st
		join workout_session_exercises e on e.id = st.session_exercise_id
		join workout_sessions ws on ws.id = e.session_id
		where ws.athlete_id = $1 and ws.id <> $2 and st.status = 'completed' and st.weight is not null
		and e.exercise_id in (select exercise_id from workout_session_exercises where session_id = $2)
		order by e.exercise_id, st.completed_at desc nulls last`, s.athleteID, sessionID)
	if err != nil {
		return nil, err
	}
	var exID string
	var l last
	if _, err := pgx.ForEachRow(rows, []any{&exID, &l.weight, &l.unit}, func() error {
		lastByExercise[exID] = l
		return nil
	}); err != nil {
		return nil, err
	}
	prev, err := loadPrevious(ctx, db, s, exercises)
	if err != nil {
		return nil, err
	}
	var deload bool
	if err := db.QueryRow(ctx, `select coalesce((select tw.is_deload from workout_sessions ws
		join training_weeks tw on tw.program_id = ws.program_id and tw.week_number = ws.week_number
		where ws.id = $1), false)`, sessionID).Scan(&deload); err != nil {
		return nil, err
	}
	out := make([]liveExercise, len(exercises))
	for i, e := range exercises {
		item := liveExercise{Row: e, Sets: []setDto{}, Previous: prev[e.ID], IsDeloadWeek: deload}
		for _, st := range sets {
			if st.SessionExerciseID == e.ID {
				item.Sets = append(item.Sets, st)
			}
		}
		if l, ok := lastByExercise[e.ExerciseID]; ok {
			w, u := l.weight, l.unit
			item.LastWeight, item.LastUnit = &w, &u
		}
		out[i] = item
	}
	return map[string]any{"session": s.dto, "exercises": out}, nil
}

// ── Mutations ───────────────────────────────────────────────────────────────

type mutationResponse struct {
	Session        *sessionDto   `json:"session,omitempty"`
	Scheduled      *scheduledDto `json:"scheduled,omitempty"`
	FinishedStatus string        `json:"finishedStatus,omitempty"`
}

// applyMutation applies one change; replaying an applied mutation id returns the stored result.
func applyMutation(ctx context.Context, db DB, userID, athleteID string, m *mutation) (json.RawMessage, error) {
	return inTx(ctx, db, func(tx DB) (json.RawMessage, error) {
		var owner string
		var stored json.RawMessage
		err := tx.QueryRow(ctx, `select user_id, result from processed_mutations where id = $1`, m.ID).Scan(&owner, &stored)
		if err == nil {
			if owner != userID {
				return nil, conflict("mutation_conflict", "Mutation id already used")
			}
			return stored, nil
		}
		if !errors.Is(err, pgx.ErrNoRows) {
			return nil, err
		}
		res, err := apply(ctx, tx, athleteID, m, actionInstant(m.At))
		if err != nil {
			return nil, err
		}
		b, err := json.Marshal(res)
		if err != nil {
			return nil, err
		}
		if _, err := tx.Exec(ctx, `insert into processed_mutations (id, user_id, result) values ($1, $2, $3)`,
			m.ID, userID, string(b)); err != nil {
			return nil, err
		}
		return b, nil
	})
}

func apply(ctx context.Context, db DB, athleteID string, m *mutation, at time.Time) (*mutationResponse, error) {
	switch m.Type {
	case "startCardio":
		return startCardio(ctx, db, athleteID, m, at)
	case "startStrength":
		id, err := startStrength(ctx, db, athleteID, m.ScheduledID, at, m.PerformedOn,
			&strengthIDs{m.SessionID, m.ExerciseIDs, m.SetIDs})
		if err != nil {
			return nil, err
		}
		s, err := ownedSession(ctx, db, athleteID, id)
		if err != nil {
			return nil, err
		}
		return &mutationResponse{Session: &s.dto}, nil
	case "moveScheduled", "skipScheduled", "restoreScheduled", "logMobility", "logSoccer":
		return applyScheduleMutation(ctx, db, athleteID, m, at)
	}

	s, err := ownedSession(ctx, db, athleteID, m.SessionID)
	if err != nil {
		return nil, err
	}
	var finished string
	switch m.Type {
	case "completeSet":
		err = completeSet(ctx, db, s, m, at)
	case "undoSet":
		err = undoSet(ctx, db, s, m.UndoSetID)
	case "startRest":
		err = setRest(ctx, db, s.dto.ID, m.Seconds, at)
	case "adjustRest":
		err = adjustRest(ctx, db, s, m.DeltaSeconds, at)
	case "toggleRestPause":
		err = toggleRestPause(ctx, db, s, at)
	case "clearRest":
		err = writeSession(ctx, db, s.dto.ID, "rest_ends_at = null, rest_paused_remaining_seconds = null")
	case "pause":
		if s.pausedAt == nil && s.open() {
			err = writeSession(ctx, db, s.dto.ID, "paused_at = $2, status = 'paused'", at)
		}
	case "resume":
		if s.pausedAt != nil {
			err = writeSession(ctx, db, s.dto.ID, "paused_at = null, paused_total_seconds = $2, status = 'inProgress'",
				s.dto.PausedTotalSeconds+secondsBetween(*s.pausedAt, at))
		}
	case "finishStrength":
		finished, err = finishStrength(ctx, db, s, at)
	case "finishCardio":
		err = finishCardio(ctx, db, s, m, at)
	case "discard":
		err = discard(ctx, db, s, at)
	case "setNote":
		err = setNote(ctx, db, s, m.NoteSetID, m.Notes)
	case "sessionNote":
		err = writeSession(ctx, db, s.dto.ID, "notes = $2", blankToNull(m.Notes))
	case "substituteExercise":
		err = substituteExercise(ctx, db, s, m.SessionExerciseID, m.ExerciseID)
	}
	if err != nil {
		return nil, err
	}
	s, err = ownedSession(ctx, db, athleteID, s.dto.ID)
	if err != nil {
		return nil, err
	}
	return &mutationResponse{Session: &s.dto, FinishedStatus: finished}, nil
}

func secondsBetween(from, to time.Time) int { return max(0, int(to.Sub(from).Milliseconds()/1000)) }

func assertOpen(s *workoutSession) error {
	if !s.open() {
		return conflict("session_closed", "The session is already finished")
	}
	return nil
}

// writeSession sets columns of a session; $1 is its id, args start at $2.
func writeSession(ctx context.Context, db DB, id, set string, args ...any) error {
	args = append([]any{id}, args...)
	args = append(args, now())
	_, err := db.Exec(ctx, fmt.Sprintf(`update workout_sessions set %s, updated_at = $%d where id = $1`, set, len(args)), args...)
	return err
}

func setRest(ctx context.Context, db DB, sessionID string, seconds int, at time.Time) error {
	return writeSession(ctx, db, sessionID, "rest_ends_at = $2, rest_paused_remaining_seconds = null",
		at.Add(time.Duration(seconds)*time.Second))
}

func startCardio(ctx context.Context, db DB, athleteID string, m *mutation, at time.Time) (*mutationResponse, error) {
	sc, err := ownedScheduled(ctx, db, athleteID, m.ScheduledID)
	if err != nil {
		return nil, err
	}
	existing, err := openSession(ctx, db, athleteID, m.ScheduledID, "conditioning")
	if err != nil {
		return nil, err
	}
	if existing != nil {
		return &mutationResponse{Session: &existing.dto}, nil
	}
	if _, err := db.Exec(ctx, `insert into workout_sessions (id, athlete_id, scheduled_workout_id, program_id,
		name_snapshot, session_type, week_number, performed_on, status, started_at)
		values ($1, $2, $3, $4, $5, 'conditioning', $6, $7, 'inProgress', $8)`, m.SessionID, athleteID, m.ScheduledID,
		sc.ProgramID, m.Name, sc.WeekNumber, m.PerformedOn, at); err != nil {
		return nil, err
	}
	if err := markScheduled(ctx, db, sc, "conditioning", "inProgress"); err != nil {
		return nil, err
	}
	s, err := ownedSession(ctx, db, athleteID, m.SessionID)
	if err != nil {
		return nil, err
	}
	return &mutationResponse{Session: &s.dto}, nil
}

// completeSet records the given planned set (or the next planned one), or an
// extra set once all are done, and starts the rest.
func completeSet(ctx context.Context, db DB, s *workoutSession, m *mutation, at time.Time) error {
	if err := assertOpen(s); err != nil {
		return err
	}
	ex, err := scanExerciseRow(db.QueryRow(ctx, `select `+exerciseRowColumns+` from workout_session_exercises
		where id = $1 and session_id = $2`, m.SessionExerciseID, s.dto.ID))
	if errors.Is(err, pgx.ErrNoRows) {
		return notFound("Session exercise")
	}
	if err != nil {
		return err
	}
	rows, err := db.Query(ctx, `select `+setColumns+` from workout_sets where session_exercise_id = $1 order by set_number`, ex.ID)
	sets, err := collect(rows, err, scanSet)
	if err != nil {
		return err
	}
	var planned *setDto
	for i := range sets {
		if m.SetID != nil && sets[i].ID == *m.SetID && sets[i].Status == "planned" {
			planned = &sets[i]
			break
		}
	}
	if planned == nil {
		for i := range sets {
			if sets[i].Status == "planned" {
				planned = &sets[i]
				break
			}
		}
	}
	if planned != nil {
		_, err = db.Exec(ctx, `update workout_sets set status = 'completed', weight = $2, reps = $3, duration_seconds = $4,
			distance_meters = $5, completed_at = $6, updated_at = $7, unit = coalesce($8, unit), rir = $9 where id = $1`,
			planned.ID, m.Weight, m.Reps, m.DurationSeconds, m.DistanceMeters, at, now(), m.Unit, m.Rir)
	} else {
		unit, number, perSide := m.Unit, 1, false
		if n := len(sets); n > 0 {
			last := sets[n-1]
			number, perSide = last.SetNumber+1, last.PerSide
			if unit == nil {
				unit = &last.Unit
			}
		}
		if unit == nil {
			var u string
			if err := db.QueryRow(ctx, `select preferred_unit from athletes where id = $1`, s.athleteID).Scan(&u); err != nil {
				return err
			}
			unit = &u
		}
		_, err = db.Exec(ctx, `insert into workout_sets (id, session_exercise_id, set_number, set_type, status, weight,
			unit, reps, duration_seconds, distance_meters, per_side, rest_target_seconds, completed_at, updated_at, rir)
			values ($1, $2, $3, 'working', 'completed', $4, $5, $6, $7, $8, $9, $10, $11, $12, $13)`, m.NewSetID, ex.ID, number,
			m.Weight, *unit, m.Reps, m.DurationSeconds, m.DistanceMeters, perSide, ex.TargetRestSeconds, at, now(), m.Rir)
	}
	if err != nil {
		return err
	}
	rest := domain.Enums.DefaultRestSeconds
	if ex.TargetRestSeconds != nil {
		rest = *ex.TargetRestSeconds
	}
	return setRest(ctx, db, s.dto.ID, rest, at)
}

// undoSet returns prescribed sets to planned and removes extra ones.
func undoSet(ctx context.Context, db DB, s *workoutSession, setID string) error {
	var number int
	var target *int
	err := db.QueryRow(ctx, `select st.set_number, e.target_sets from workout_sets st
		join workout_session_exercises e on e.id = st.session_exercise_id where st.id = $1 and e.session_id = $2`,
		setID, s.dto.ID).Scan(&number, &target)
	if errors.Is(err, pgx.ErrNoRows) {
		return notFound("Set")
	}
	if err != nil {
		return err
	}
	if target == nil || number > *target {
		_, err = db.Exec(ctx, `delete from workout_sets where id = $1`, setID)
	} else {
		_, err = db.Exec(ctx, `update workout_sets set status = 'planned', weight = null, reps = null, rir = null, completed_at = null,
			updated_at = $2 where id = $1`, setID, now())
	}
	return err
}

// adjustRest adds delta seconds (possibly negative) to the running or paused rest.
func adjustRest(ctx context.Context, db DB, s *workoutSession, delta int, at time.Time) error {
	if paused := s.dto.RestPausedRemainingSeconds; paused != nil {
		return writeSession(ctx, db, s.dto.ID, "rest_paused_remaining_seconds = $2", min(3600, max(0, *paused+delta)))
	}
	remaining := domain.RestRemainingSeconds(at, s.restEndsAt)
	if remaining == nil {
		return nil
	}
	if next := *remaining + delta; next > 0 {
		return setRest(ctx, db, s.dto.ID, next, at)
	}
	return writeSession(ctx, db, s.dto.ID, "rest_ends_at = null, rest_paused_remaining_seconds = null")
}

// toggleRestPause pauses a running rest or resumes a paused one.
func toggleRestPause(ctx context.Context, db DB, s *workoutSession, at time.Time) error {
	if paused := s.dto.RestPausedRemainingSeconds; paused != nil {
		return setRest(ctx, db, s.dto.ID, *paused, at)
	}
	remaining := domain.RestRemainingSeconds(at, s.restEndsAt)
	if remaining == nil || *remaining == 0 {
		return nil
	}
	return writeSession(ctx, db, s.dto.ID, "rest_ends_at = null, rest_paused_remaining_seconds = $2", *remaining)
}

func closeSession(ctx context.Context, db DB, s *workoutSession, status string, at time.Time) error {
	paused := s.dto.PausedTotalSeconds
	if s.pausedAt != nil {
		paused += secondsBetween(*s.pausedAt, at)
	}
	return writeSession(ctx, db, s.dto.ID, `status = $2, ended_at = $3, paused_at = null, paused_total_seconds = $4,
		rest_ends_at = null, rest_paused_remaining_seconds = null`, status, at, paused)
}

func scheduledOf(ctx context.Context, db DB, s *workoutSession) (*scheduledDto, error) {
	if s.dto.ScheduledWorkoutID == nil {
		return nil, nil
	}
	sc, err := scanScheduled(db.QueryRow(ctx, `select `+scheduledColumns+` from scheduled_workouts s where s.id = $1`,
		*s.dto.ScheduledWorkoutID))
	if errors.Is(err, pgx.ErrNoRows) {
		return nil, nil
	}
	return &sc, err
}

// finishStrength marks sets never done as skipped; any makes the session partial.
func finishStrength(ctx context.Context, db DB, s *workoutSession, at time.Time) (string, error) {
	if err := assertOpen(s); err != nil {
		return "", err
	}
	tag, err := db.Exec(ctx, `update workout_sets set status = 'skipped', updated_at = $2 where status = 'planned'
		and session_exercise_id in (select id from workout_session_exercises where session_id = $1)`, s.dto.ID, now())
	if err != nil {
		return "", err
	}
	var done int
	if err := db.QueryRow(ctx, `select count(*) from workout_sets where status = 'completed'
		and session_exercise_id in (select id from workout_session_exercises where session_id = $1)`, s.dto.ID).Scan(&done); err != nil {
		return "", err
	}
	status := "partial"
	if tag.RowsAffected() == 0 && done > 0 {
		status = "completed"
	}
	if err := closeSession(ctx, db, s, status, at); err != nil {
		return "", err
	}
	sc, err := scheduledOf(ctx, db, s)
	if err != nil || sc == nil {
		return status, err
	}
	return status, markScheduled(ctx, db, *sc, "strength", status)
}

// finishCardio stops a cardio clock and records the block with its active time.
func finishCardio(ctx context.Context, db DB, s *workoutSession, m *mutation, at time.Time) error {
	if err := assertOpen(s); err != nil {
		return err
	}
	seconds := domain.ElapsedSeconds(s.startedAt, at, s.pausedAt, s.dto.PausedTotalSeconds)
	if seconds < 1 {
		return fail("cardio_empty", "Cardio block has no recorded time", 422)
	}
	// On strength days the block belongs to that day's strength session.
	var strengthID *string
	if s.dto.ScheduledWorkoutID != nil {
		var id string
		err := db.QueryRow(ctx, `select id from workout_sessions where scheduled_workout_id = $1
			and session_type = 'strength' and status <> 'cancelled' order by started_at desc limit 1`,
			*s.dto.ScheduledWorkoutID).Scan(&id)
		if err == nil {
			strengthID = &id
		} else if !errors.Is(err, pgx.ErrNoRows) {
			return err
		}
	}
	if _, err := db.Exec(ctx, `insert into cardio_sessions (id, athlete_id, scheduled_workout_id, workout_session_id,
		modality, performed_on, started_at, duration_seconds, distance_meters, session_rpe)
		values ($1, $2, $3, $4, $5, $6, $7, $8, $9, $10)`, newID(), s.athleteID, s.dto.ScheduledWorkoutID, strengthID,
		m.Modality, s.dto.PerformedOn, s.startedAt, seconds, m.CardioDistance, m.Rpe); err != nil {
		return err
	}
	if err := closeSession(ctx, db, s, "completed", at); err != nil {
		return err
	}
	sc, err := scheduledOf(ctx, db, s)
	if err != nil || sc == nil {
		return err
	}
	return markScheduled(ctx, db, *sc, "conditioning", "completed")
}

// discard keeps recorded sets as cancelled history; the day becomes pending again.
func discard(ctx context.Context, db DB, s *workoutSession, at time.Time) error {
	if err := assertOpen(s); err != nil {
		return err
	}
	if err := closeSession(ctx, db, s, "cancelled", at); err != nil {
		return err
	}
	sc, err := scheduledOf(ctx, db, s)
	if err != nil || sc == nil || sc.Status != "inProgress" {
		return err
	}
	return markScheduled(ctx, db, *sc, s.dto.SessionType, "scheduled")
}

// ── Routes ──────────────────────────────────────────────────────────────────

func (s *Server) openSessionRoute(r *request) (any, error) {
	a, err := r.athlete(s.db)
	if err != nil {
		return nil, err
	}
	id, err := r.param("id")
	if err != nil {
		return nil, err
	}
	typ := r.PathValue("type")
	if !contains(domain.Enums.SessionTypes, typ) {
		return nil, invalid("Invalid option: type")
	}
	if _, err := ownedScheduled(r.Context(), s.db, a.ID, id); err != nil {
		return nil, err
	}
	o, err := openSession(r.Context(), s.db, a.ID, id, typ)
	if err != nil || o == nil {
		return nil, err
	}
	return o.dto, nil
}

type cardioLoggedDto struct {
	ID              string   `json:"id"`
	Modality        string   `json:"modality"`
	DurationSeconds int      `json:"durationSeconds"`
	DistanceMeters  *float64 `json:"distanceMeters"`
	SessionRpe      *int     `json:"sessionRpe"`
	PerformedOn     Date     `json:"performedOn"`
}

func (s *Server) cardioLogged(r *request) (any, error) {
	a, err := r.athlete(s.db)
	if err != nil {
		return nil, err
	}
	id, err := r.param("id")
	if err != nil {
		return nil, err
	}
	rows, err := s.db.Query(r.Context(), `select id, modality, duration_seconds, distance_meters, session_rpe, performed_on
		from cardio_sessions where athlete_id = $1 and scheduled_workout_id = $2 order by created_at`, a.ID, id)
	return collect(rows, err, func(row pgx.Row) (cardioLoggedDto, error) {
		var c cardioLoggedDto
		return c, row.Scan(&c.ID, &c.Modality, &c.DurationSeconds, &c.DistanceMeters, &c.SessionRpe, &c.PerformedOn)
	})
}

func (s *Server) startStrengthRoute(r *request) (any, error) {
	a, err := r.athlete(s.db)
	if err != nil {
		return nil, err
	}
	f, err := r.body()
	if err != nil {
		return nil, err
	}
	scheduledID, at, performedOn := f.uuid("scheduledId"), f.instant("at"), f.date("performedOn")
	if err := f.done(); err != nil {
		return nil, err
	}
	id, err := startStrength(r.Context(), s.db, a.ID, scheduledID, actionInstant(at), performedOn, nil)
	if err != nil {
		return nil, err
	}
	return created{map[string]string{"id": id}}, nil
}

func (s *Server) liveRoute(r *request) (any, error) {
	a, err := r.athlete(s.db)
	if err != nil {
		return nil, err
	}
	id, err := r.param("id")
	if err != nil {
		return nil, err
	}
	return loadLive(r.Context(), s.db, a.ID, id)
}

func (s *Server) mutationsRoute(r *request) (any, error) {
	u, err := r.authed()
	if err != nil {
		return nil, err
	}
	a, err := requireAthlete(r.Context(), s.db, u.ID)
	if err != nil {
		return nil, err
	}
	f, err := r.body()
	if err != nil {
		return nil, err
	}
	m, err := parseMutation(f)
	if err != nil {
		return nil, err
	}
	return applyMutation(r.Context(), s.db, u.ID, a.ID, m)
}

func contains(values []string, v string) bool {
	for _, x := range values {
		if x == v {
			return true
		}
	}
	return false
}
