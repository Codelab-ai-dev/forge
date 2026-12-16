package api

import (
	"context"
	"errors"
	"time"

	"forge/server/domain"

	"github.com/jackc/pgx/v5"
)

type programDto struct {
	ID            string   `json:"id"`
	Name          string   `json:"name"`
	Description   *string  `json:"description"`
	Goals         []string `json:"goals"`
	DurationWeeks int      `json:"durationWeeks"`
	StartDate     *Date    `json:"startDate"`
	Status        string   `json:"status"`
	Cycle         int      `json:"cycle"`
	CreatedAt     string   `json:"createdAt"`
}

const programColumns = `id, name, description, goals, duration_weeks, start_date, status, cycle, created_at`

func scanProgram(row pgx.Row) (programDto, error) {
	var p programDto
	var createdAt time.Time
	err := row.Scan(&p.ID, &p.Name, &p.Description, &p.Goals, &p.DurationWeeks, &p.StartDate, &p.Status, &p.Cycle, &createdAt)
	if p.Goals == nil {
		p.Goals = []string{}
	}
	p.CreatedAt = iso(createdAt)
	return p, err
}

type phaseDto struct {
	ID          string   `json:"id"`
	PhaseNumber int      `json:"phaseNumber"`
	Name        string   `json:"name"`
	Goals       []string `json:"goals"`
	StartWeek   int      `json:"startWeek"`
	EndWeek     int      `json:"endWeek"`
}

type scheduledDto struct {
	ID            string  `json:"id"`
	ProgramID     string  `json:"programId"`
	TemplateID    *string `json:"templateId"`
	Cycle         int     `json:"cycle"`
	WeekNumber    int     `json:"weekNumber"`
	NameSnapshot  string  `json:"nameSnapshot"`
	SessionType   string  `json:"sessionType"`
	ScheduledDate Date    `json:"scheduledDate"`
	OriginalDate  Date    `json:"originalDate"`
	Status        string  `json:"status"`
}

const scheduledColumns = `s.id, s.program_id, s.template_id, s.cycle, s.week_number, s.name_snapshot, s.session_type,
	s.scheduled_date, s.original_date, s.status`

func scanScheduled(row pgx.Row) (scheduledDto, error) {
	var s scheduledDto
	err := row.Scan(&s.ID, &s.ProgramID, &s.TemplateID, &s.Cycle, &s.WeekNumber, &s.NameSnapshot, &s.SessionType,
		&s.ScheduledDate, &s.OriginalDate, &s.Status)
	return s, err
}

func collect[T any](rows pgx.Rows, err error, scan func(pgx.Row) (T, error)) ([]T, error) {
	if err != nil {
		return nil, err
	}
	return pgx.CollectRows(rows, func(row pgx.CollectableRow) (T, error) { return scan(row) })
}

// importBlueprint copies a blueprint into editable rows owned by the athlete, as a draft.
func importBlueprint(ctx context.Context, db DB, bp domain.ProgramBlueprint, athleteID string) (string, error) {
	return importBlueprintAs(ctx, db, bp, programScope{AthleteID: &athleteID, Status: "draft"})
}

// importBlueprintAs imports a blueprint into the given scope (an athlete's programs or a coach library).
func importBlueprintAs(ctx context.Context, db DB, bp domain.ProgramBlueprint, sc programScope) (string, error) {
	return inTx(ctx, db, func(tx DB) (string, error) {
		if err := EnsureLibraries(ctx, tx); err != nil {
			return "", err
		}
		doc, err := documentFromBlueprint(ctx, tx, bp)
		if err != nil {
			return "", err
		}
		sc.SeedKey = &bp.Key
		return insertProgram(ctx, tx, sc, doc)
	})
}

func nonNil(s []string) []string {
	if s == nil {
		return []string{}
	}
	return s
}

func ownedProgram(ctx context.Context, db DB, athleteID, programID string) (programDto, error) {
	p, err := scanProgram(db.QueryRow(ctx, `select `+programColumns+` from training_programs
		where id = $1 and athlete_id = $2`, programID, athleteID))
	if errors.Is(err, pgx.ErrNoRows) {
		return p, notFound("Program")
	}
	return p, err
}

// cycleHasRecords tells whether any session of the current cycle has an outcome.
func cycleHasRecords(ctx context.Context, db DB, p programDto) (bool, error) {
	var found bool
	err := db.QueryRow(ctx, `select exists (select 1 from scheduled_workouts
		where program_id = $1 and cycle = $2 and status <> 'scheduled')`, p.ID, p.Cycle).Scan(&found)
	return found, err
}

// scheduleCycle makes the program the active one on start and regenerates the calendar of cycle.
func scheduleCycle(ctx context.Context, db DB, athleteID string, p programDto, cycle int, start Date) error {
	t := now()
	if _, err := db.Exec(ctx, `update training_programs set status = 'paused', paused_at = $1, updated_at = $1
		where athlete_id = $2 and status = 'active' and id <> $3`, t, athleteID, p.ID); err != nil {
		return err
	}
	if _, err := db.Exec(ctx, `update training_programs set start_date = $1, status = 'active', cycle = $2,
		paused_at = null, updated_at = $3 where id = $4`, start, cycle, t, p.ID); err != nil {
		return err
	}
	if _, err := db.Exec(ctx, `delete from scheduled_workouts where program_id = $1 and cycle = $2`, p.ID, cycle); err != nil {
		return err
	}
	byID, slots, err := cycleTemplates(ctx, db, p.ID)
	if err != nil {
		return err
	}
	batch := &pgx.Batch{}
	for _, s := range domain.GenerateSchedule(string(start), p.DurationWeeks, slots) {
		t := byID[s.TemplateID]
		batch.Queue(`insert into scheduled_workouts (id, program_id, template_id, cycle, week_number, name_snapshot,
			session_type, scheduled_date, original_date, status) values ($1, $2, $3, $4, $5, $6, $7, $8, $8, 'scheduled')`,
			newID(), p.ID, s.TemplateID, cycle, s.WeekNumber, t.name, t.sessionType, Date(s.Date))
	}
	return sendBatch(ctx, db, batch)
}

type cycleTemplate struct {
	id, name, sessionType string
	weekday               int
}

// cycleTemplates are the program's schedulable (non-rest) templates, by id and as schedule slots.
func cycleTemplates(ctx context.Context, db DB, programID string) (map[string]cycleTemplate, []domain.TemplateSlot, error) {
	rows, err := db.Query(ctx, `select id, name, session_type, weekday from workout_templates
		where program_id = $1 and session_type <> 'rest' order by sort_order`, programID)
	templates, err := collect(rows, err, func(row pgx.Row) (cycleTemplate, error) {
		var t cycleTemplate
		return t, row.Scan(&t.id, &t.name, &t.sessionType, &t.weekday)
	})
	if err != nil {
		return nil, nil, err
	}
	byID := map[string]cycleTemplate{}
	slots := make([]domain.TemplateSlot, len(templates))
	for i, t := range templates {
		byID[t.id] = t
		slots[i] = domain.TemplateSlot{TemplateID: t.id, Weekday: t.weekday}
	}
	return byID, slots, nil
}

func sendBatch(ctx context.Context, db DB, b *pgx.Batch) error {
	if b.Len() == 0 {
		return nil
	}
	tx, ok := db.(interface {
		SendBatch(context.Context, *pgx.Batch) pgx.BatchResults
	})
	if !ok {
		return errors.New("database handle cannot send batches")
	}
	return tx.SendBatch(ctx, b).Close()
}

func activateProgram(ctx context.Context, db DB, athleteID, programID string, start Date) error {
	_, err := inTx(ctx, db, func(tx DB) (struct{}, error) {
		p, err := ownedProgram(ctx, tx, athleteID, programID)
		if err != nil {
			return struct{}{}, err
		}
		started, err := cycleHasRecords(ctx, tx, p)
		if err != nil {
			return struct{}{}, err
		}
		if started {
			return struct{}{}, conflict("cycle_started",
				"The current cycle already has recorded sessions; restart the program instead of changing its start date.")
		}
		return struct{}{}, scheduleCycle(ctx, tx, athleteID, p, p.Cycle, start)
	})
	return err
}

type startProgramResponse struct {
	Program   programDto `json:"program"`
	Restarted bool       `json:"restarted"`
}

// startProgram reschedules the current cycle when nothing was recorded, else opens a new one.
func startProgram(ctx context.Context, db DB, athleteID, programID string, start Date) (startProgramResponse, error) {
	return inTx(ctx, db, func(tx DB) (startProgramResponse, error) {
		p, err := ownedProgram(ctx, tx, athleteID, programID)
		if err != nil {
			return startProgramResponse{}, err
		}
		restarted, err := cycleHasRecords(ctx, tx, p)
		if err != nil {
			return startProgramResponse{}, err
		}
		cycle := p.Cycle
		if restarted {
			cycle++
		}
		if err := scheduleCycle(ctx, tx, athleteID, p, cycle, start); err != nil {
			return startProgramResponse{}, err
		}
		p, err = ownedProgram(ctx, tx, athleteID, programID)
		return startProgramResponse{p, restarted}, err
	})
}

func weekRules(ctx context.Context, db DB, programID string) ([]domain.WeekRule, error) {
	rows, err := db.Query(ctx, `select w.week_number, p.phase_number, w.main_sets_min, w.main_sets_max, w.main_reps_min,
		w.main_reps_max, w.rir_min, w.rir_max, w.accessory_sets_cap, w.is_deload, w.cardio_target_minutes, w.notes
		from training_weeks w join training_phases p on p.id = w.phase_id where w.program_id = $1 order by w.week_number`, programID)
	return collect(rows, err, func(row pgx.Row) (domain.WeekRule, error) {
		var w domain.WeekRule
		return w, row.Scan(&w.WeekNumber, &w.PhaseNumber, &w.MainSetsMin, &w.MainSetsMax, &w.MainRepsMin, &w.MainRepsMax,
			&w.RirMin, &w.RirMax, &w.AccessorySetsCap, &w.IsDeload, &w.CardioTargetMinutes, &w.Notes)
	})
}

func phases(ctx context.Context, db DB, programID string) ([]phaseDto, error) {
	rows, err := db.Query(ctx, `select id, phase_number, name, goals, start_week, end_week from training_phases
		where program_id = $1 order by phase_number`, programID)
	return collect(rows, err, func(row pgx.Row) (phaseDto, error) {
		var p phaseDto
		err := row.Scan(&p.ID, &p.PhaseNumber, &p.Name, &p.Goals, &p.StartWeek, &p.EndWeek)
		p.Goals = nonNil(p.Goals)
		return p, err
	})
}

// ownedScheduled is a scheduled workout of one of the athlete's programs.
func ownedScheduled(ctx context.Context, db DB, athleteID, scheduledID string) (scheduledDto, error) {
	s, err := scanScheduled(db.QueryRow(ctx, `select `+scheduledColumns+` from scheduled_workouts s
		join training_programs p on p.id = s.program_id where s.id = $1 and p.athlete_id = $2`, scheduledID, athleteID))
	if errors.Is(err, pgx.ErrNoRows) {
		return s, notFound("Scheduled workout")
	}
	return s, err
}

// planFor resolves what a template prescribes in a program week; nil when the template is gone.
func planFor(ctx context.Context, db DB, templateID string, weekNumber int) (*domain.SessionPlan, error) {
	var programID, name, typ string
	var focus, notes *string
	err := db.QueryRow(ctx, `select program_id, name, focus, notes, session_type from workout_templates where id = $1`,
		templateID).Scan(&programID, &name, &focus, &notes, &typ)
	if errors.Is(err, pgx.ErrNoRows) {
		return nil, nil
	}
	if err != nil {
		return nil, err
	}
	rules, err := weekRules(ctx, db, programID)
	if err != nil {
		return nil, err
	}
	var week *domain.WeekRule
	for i := range rules {
		if rules[i].WeekNumber == weekNumber {
			week = &rules[i]
			break
		}
	}
	rows, err := db.Query(ctx, `select te.id, coalesce(ex.id, mob.id), coalesce(ex.name, mob.name), mob.id is not null,
		ex.load_type, te.notes, te.role, te.base_sets, te.base_reps_min, te.base_reps_max, te.duration_seconds,
		te.distance_meters, te.rest_seconds, te.per_side, te.from_week, te.to_week
		from workout_template_exercises te
		left join exercises ex on ex.id = te.exercise_id
		left join mobility_exercises mob on mob.id = te.mobility_exercise_id
		where te.template_id = $1 order by te.sort_order`, templateID)
	inputs, err := collect(rows, err, func(row pgx.Row) (domain.TemplateExerciseInput, error) {
		var e domain.TemplateExerciseInput
		p := &e.Template
		return e, row.Scan(&e.TemplateExerciseID, &e.ExerciseID, &e.Name, &e.IsMobility, &e.LoadType, &e.Notes,
			&p.Role, &p.BaseSets, &p.BaseRepsMin, &p.BaseRepsMax, &p.DurationSeconds, &p.DistanceMeters,
			&p.RestSeconds, &p.PerSide, &p.FromWeek, &p.ToWeek)
	})
	if err != nil {
		return nil, err
	}
	rows, err = db.Query(ctx, `select modality, description, target_minutes, warmup_minutes, cooldown_minutes, repeats,
		work_seconds, recovery_seconds from cardio_prescriptions
		where template_id = $1 and from_week <= $2 and to_week >= $2 order by from_week`, templateID, weekNumber)
	cardio, err := collect(rows, err, func(row pgx.Row) (domain.PlannedCardio, error) {
		var c domain.PlannedCardio
		return c, row.Scan(&c.Modality, &c.Description, &c.TargetMinutes, &c.WarmupMinutes, &c.CooldownMinutes,
			&c.Repeats, &c.WorkSeconds, &c.RecoverySeconds)
	})
	if err != nil {
		return nil, err
	}
	plan := domain.PlanSession(name, focus, notes, typ, weekNumber, week, inputs, cardio)
	return &plan, nil
}

func planForScheduled(ctx context.Context, db DB, s scheduledDto) (*domain.SessionPlan, error) {
	if s.TemplateID == nil {
		return nil, nil
	}
	return planFor(ctx, db, *s.TemplateID, s.WeekNumber)
}

// ── Routes ──────────────────────────────────────────────────────────────────

func (s *Server) listPrograms(r *request) (any, error) {
	a, err := r.athlete(s.db)
	if err != nil {
		return nil, err
	}
	rows, err := s.db.Query(r.Context(), `select `+programColumns+` from training_programs
		where athlete_id = $1 order by created_at desc`, a.ID)
	return collect(rows, err, scanProgram)
}

func (s *Server) activeProgram(r *request) (any, error) {
	a, err := r.athlete(s.db)
	if err != nil {
		return nil, err
	}
	ctx := r.Context()
	p, err := scanProgram(s.db.QueryRow(ctx, `select `+programColumns+` from training_programs
		where athlete_id = $1 and status = 'active' limit 1`, a.ID))
	if errors.Is(err, pgx.ErrNoRows) || err == nil && p.StartDate == nil {
		return nil, nil
	}
	if err != nil {
		return nil, err
	}
	rows, err := s.db.Query(ctx, `select `+scheduledColumns+` from scheduled_workouts s
		where s.program_id = $1 and s.cycle = $2 order by s.scheduled_date, s.created_at`, p.ID, p.Cycle)
	schedule, err := collect(rows, err, scanScheduled)
	if err != nil {
		return nil, err
	}
	ph, err := phases(ctx, s.db, p.ID)
	if err != nil {
		return nil, err
	}
	return map[string]any{"program": p, "phases": ph, "schedule": schedule}, nil
}

func (s *Server) programDetail(r *request) (any, error) {
	a, err := r.athlete(s.db)
	if err != nil {
		return nil, err
	}
	id, err := r.param("id")
	if err != nil {
		return nil, err
	}
	p, err := ownedProgram(r.Context(), s.db, a.ID, id)
	if err != nil {
		return nil, err
	}
	ph, err := phases(r.Context(), s.db, id)
	if err != nil {
		return nil, err
	}
	weeks, err := weekRules(r.Context(), s.db, id)
	if err != nil {
		return nil, err
	}
	return map[string]any{"program": p, "phases": ph, "weeks": weeks}, nil
}

func startBody(r *request) (Date, error) {
	f, err := r.body()
	if err != nil {
		return "", err
	}
	start := f.date("start")
	return start, f.done()
}

func (s *Server) importProgram(r *request) (any, error) {
	a, err := r.athlete(s.db)
	if err != nil {
		return nil, err
	}
	f, err := r.body()
	if err != nil {
		return nil, err
	}
	key := f.str("blueprintKey", 0, 80)
	start := f.date("start")
	if err := f.done(); err != nil {
		return nil, err
	}
	bp, ok := domain.Blueprint(key)
	if !ok {
		return nil, fail("unknown_program", "Unknown program", 400)
	}
	return inTx(r.Context(), s.db, func(tx DB) (startProgramResponse, error) {
		id, err := importBlueprint(r.Context(), tx, bp, a.ID)
		if err != nil {
			return startProgramResponse{}, err
		}
		return startProgram(r.Context(), tx, a.ID, id, start)
	})
}

func (s *Server) startProgram(r *request) (any, error) {
	a, err := r.athlete(s.db)
	if err != nil {
		return nil, err
	}
	id, err := r.param("id")
	if err != nil {
		return nil, err
	}
	start, err := startBody(r)
	if err != nil {
		return nil, err
	}
	return startProgram(r.Context(), s.db, a.ID, id, start)
}

func (s *Server) activateProgram(r *request) (any, error) {
	a, err := r.athlete(s.db)
	if err != nil {
		return nil, err
	}
	id, err := r.param("id")
	if err != nil {
		return nil, err
	}
	start, err := startBody(r)
	if err != nil {
		return nil, err
	}
	if err := activateProgram(r.Context(), s.db, a.ID, id, start); err != nil {
		return nil, err
	}
	return map[string]bool{"ok": true}, nil
}

// pauseProgram keeps the calendar as it is.
func (s *Server) pauseProgram(r *request) (any, error) {
	a, err := r.athlete(s.db)
	if err != nil {
		return nil, err
	}
	id, err := r.param("id")
	if err != nil {
		return nil, err
	}
	p, err := ownedProgram(r.Context(), s.db, a.ID, id)
	if err != nil {
		return nil, err
	}
	if p.Status != "active" {
		return nil, conflict("program_not_active", "Only an active program can be paused")
	}
	t := now()
	return scanProgram(s.db.QueryRow(r.Context(), `update training_programs set status = 'paused', paused_at = $1,
		updated_at = $1 where id = $2 returning `+programColumns, t, id))
}

func (s *Server) getScheduled(r *request) (any, error) {
	a, err := r.athlete(s.db)
	if err != nil {
		return nil, err
	}
	id, err := r.param("id")
	if err != nil {
		return nil, err
	}
	return ownedScheduled(r.Context(), s.db, a.ID, id)
}

func (s *Server) scheduledPlan(r *request) (any, error) {
	a, err := r.athlete(s.db)
	if err != nil {
		return nil, err
	}
	id, err := r.param("id")
	if err != nil {
		return nil, err
	}
	sc, err := ownedScheduled(r.Context(), s.db, a.ID, id)
	if err != nil {
		return nil, err
	}
	return planForScheduled(r.Context(), s.db, sc)
}
