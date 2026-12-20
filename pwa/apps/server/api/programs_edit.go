package api

// Program editor, built-in blueprints and the coach program library. Owned by
// the programs agent.

import (
	"context"
	"encoding/json"
	"errors"
	"io"
	"net/http"
	"strings"
	"unicode/utf8"

	"forge/server/domain"

	"github.com/jackc/pgx/v5"
)

func invalidProgram(is *domain.Issue) *ForgeError {
	e := fail("invalid_program", is.Text, 400)
	e.Issue = is
	return e
}

func programIssue(code, text string, kv ...any) *ForgeError {
	is := &domain.Issue{Code: code, Params: map[string]any{}, Text: text}
	for k := 0; k+1 < len(kv); k += 2 {
		is.Params[kv[k].(string)] = kv[k+1]
	}
	return invalidProgram(is)
}

// ── Scopes and storage ──────────────────────────────────────────────────────

// programScope says whose programs a new program joins: an athlete's, or (AthleteID nil) a coach's library.
type programScope struct {
	AthleteID       *string
	OwnerUserID     *string
	SourceProgramID *string
	AssignedBy      *string
	SeedKey         *string
	Status          string
}

// insertProgram stores a whole document as a new program; template ids in doc are ignored.
func insertProgram(ctx context.Context, db DB, sc programScope, doc *domain.ProgramDocument) (string, error) {
	return inTx(ctx, db, func(tx DB) (string, error) {
		programID := newID()
		if _, err := tx.Exec(ctx, `insert into training_programs (id, athlete_id, owner_user_id, source_program_id,
			assigned_by_user_id, seed_key, name, description, goals, duration_weeks, status)
			values ($1, $2, $3, $4, $5, $6, $7, $8, $9, $10, $11)`, programID, sc.AthleteID, sc.OwnerUserID,
			sc.SourceProgramID, sc.AssignedBy, sc.SeedKey, doc.Name, doc.Description, nonNil(doc.Goals),
			doc.DurationWeeks, sc.Status); err != nil {
			return "", err
		}
		if err := insertPhasesAndWeeks(ctx, tx, programID, doc); err != nil {
			return "", err
		}
		for i := range doc.Templates {
			t := &doc.Templates[i]
			id := newID()
			if _, err := tx.Exec(ctx, `insert into workout_templates (id, program_id, seed_key, name, focus, session_type,
				weekday, sort_order, estimated_minutes, is_leg_demanding, notes)
				values ($1, $2, $3, $4, $5, $6, $7, $8, $9, $10, $11)`, id, programID, t.SeedKey, t.Name, t.Focus,
				t.SessionType, t.Weekday, i, t.EstimatedMinutes, t.IsLegDemanding, t.Notes); err != nil {
				return "", err
			}
			if err := insertTemplateBody(ctx, tx, id, t); err != nil {
				return "", err
			}
		}
		return programID, nil
	})
}

func insertPhasesAndWeeks(ctx context.Context, db DB, programID string, doc *domain.ProgramDocument) error {
	phaseIDs := map[int]string{}
	for _, p := range doc.Phases {
		id := newID()
		phaseIDs[p.PhaseNumber] = id
		if _, err := db.Exec(ctx, `insert into training_phases (id, program_id, phase_number, name, goals, start_week, end_week)
			values ($1, $2, $3, $4, $5, $6, $7)`, id, programID, p.PhaseNumber, p.Name, nonNil(p.Goals), p.StartWeek, p.EndWeek); err != nil {
			return err
		}
	}
	for _, w := range doc.Weeks {
		if _, err := db.Exec(ctx, `insert into training_weeks (id, program_id, phase_id, week_number, is_deload,
			main_sets_min, main_sets_max, main_reps_min, main_reps_max, rir_min, rir_max, accessory_sets_cap,
			cardio_target_minutes, notes) values ($1, $2, $3, $4, $5, $6, $7, $8, $9, $10, $11, $12, $13, $14)`,
			newID(), programID, phaseIDs[w.PhaseNumber], w.WeekNumber, w.IsDeload, w.MainSetsMin, w.MainSetsMax,
			w.MainRepsMin, w.MainRepsMax, w.RirMin, w.RirMax, w.AccessorySetsCap, w.CardioTargetMinutes, w.Notes); err != nil {
			return err
		}
	}
	return nil
}

// insertTemplateBody stores the exercises and cardio blocks of a template.
func insertTemplateBody(ctx context.Context, db DB, templateID string, t *domain.TemplateDocument) error {
	for order, e := range t.Exercises {
		if _, err := db.Exec(ctx, `insert into workout_template_exercises (id, template_id, exercise_id,
			mobility_exercise_id, sort_order, role, base_sets, base_reps_min, base_reps_max, duration_seconds,
			distance_meters, rest_seconds, per_side, from_week, to_week, notes)
			values ($1, $2, $3, $4, $5, $6, $7, $8, $9, $10, $11, $12, $13, $14, $15, $16)`,
			newID(), templateID, e.ExerciseID, e.MobilityExerciseID, order, e.Role, e.BaseSets, e.BaseRepsMin,
			e.BaseRepsMax, e.DurationSeconds, e.DistanceMeters, e.RestSeconds, e.PerSide, e.FromWeek, e.ToWeek, e.Notes); err != nil {
			return err
		}
	}
	for _, c := range t.Cardio {
		if _, err := db.Exec(ctx, `insert into cardio_prescriptions (id, template_id, from_week, to_week, modality,
			target_minutes, warmup_minutes, cooldown_minutes, repeats, work_seconds, recovery_seconds, description)
			values ($1, $2, $3, $4, $5, $6, $7, $8, $9, $10, $11, $12)`, newID(), templateID, c.FromWeek, c.ToWeek,
			c.Modality, c.TargetMinutes, c.WarmupMinutes, c.CooldownMinutes, c.Repeats, c.WorkSeconds,
			c.RecoverySeconds, c.Description); err != nil {
			return err
		}
	}
	return nil
}

// documentFromBlueprint resolves a built-in program's exercise keys to library ids.
func documentFromBlueprint(ctx context.Context, db DB, bp domain.ProgramBlueprint) (*domain.ProgramDocument, error) {
	exerciseIDs, err := idsBySeedKey(ctx, db, "exercises")
	if err != nil {
		return nil, err
	}
	mobilityIDs, err := idsBySeedKey(ctx, db, "mobility_exercises")
	if err != nil {
		return nil, err
	}
	doc := &domain.ProgramDocument{Name: bp.Name, Description: &bp.Description, Goals: nonNil(bp.Goals),
		DurationWeeks: bp.DurationWeeks, Weeks: bp.Weeks}
	for _, p := range bp.Phases {
		doc.Phases = append(doc.Phases, domain.PhaseDocument{PhaseNumber: p.Number, Name: p.Name, Goals: nonNil(p.Goals),
			StartWeek: p.StartWeek, EndWeek: p.EndWeek})
	}
	for _, t := range bp.Templates {
		key := t.Key
		td := domain.TemplateDocument{Name: t.Name, Focus: t.Focus, SessionType: t.Type, Weekday: t.Weekday,
			IsLegDemanding: t.IsLegDemanding, Notes: t.Notes, SeedKey: &key,
			Exercises: []domain.TemplateExerciseDocument{}, Cardio: []domain.CardioBlockDocument{}}
		for _, e := range t.Exercises {
			var exerciseID, mobilityID *string
			if e.ExerciseKey != nil {
				if id, ok := exerciseIDs[*e.ExerciseKey]; ok {
					exerciseID = &id
				}
			}
			if e.MobilityKey != nil {
				if id, ok := mobilityIDs[*e.MobilityKey]; ok {
					mobilityID = &id
				}
			}
			if exerciseID == nil && mobilityID == nil {
				return nil, fail("missing_seed", "Missing seed exercise", 500)
			}
			p := e.Prescription
			td.Exercises = append(td.Exercises, domain.TemplateExerciseDocument{ExerciseID: exerciseID,
				MobilityExerciseID: mobilityID, Role: p.Role, BaseSets: p.BaseSets, BaseRepsMin: p.BaseRepsMin,
				BaseRepsMax: p.BaseRepsMax, DurationSeconds: p.DurationSeconds, DistanceMeters: p.DistanceMeters,
				RestSeconds: p.RestSeconds, PerSide: p.PerSide, FromWeek: p.FromWeek, ToWeek: p.ToWeek, Notes: e.Notes})
		}
		for _, c := range t.Cardio {
			td.Cardio = append(td.Cardio, domain.CardioBlockDocument{FromWeek: c.FromWeek, ToWeek: c.ToWeek,
				Modality: c.Modality, Description: c.Description, TargetMinutes: c.TargetMinutes,
				WarmupMinutes: c.WarmupMinutes, CooldownMinutes: c.CooldownMinutes, Repeats: c.Repeats,
				WorkSeconds: c.WorkSeconds, RecoverySeconds: c.RecoverySeconds})
		}
		doc.Templates = append(doc.Templates, td)
	}
	return doc, nil
}

// loadDocument reads a program as a document.
func loadDocument(ctx context.Context, db DB, programID string) (*domain.ProgramDocument, error) {
	doc := &domain.ProgramDocument{}
	err := db.QueryRow(ctx, `select name, description, goals, duration_weeks from training_programs where id = $1`,
		programID).Scan(&doc.Name, &doc.Description, &doc.Goals, &doc.DurationWeeks)
	if err != nil {
		return nil, err
	}
	doc.Goals = nonNil(doc.Goals)
	ph, err := phases(ctx, db, programID)
	if err != nil {
		return nil, err
	}
	doc.Phases = []domain.PhaseDocument{}
	for _, p := range ph {
		doc.Phases = append(doc.Phases, domain.PhaseDocument{PhaseNumber: p.PhaseNumber, Name: p.Name, Goals: p.Goals,
			StartWeek: p.StartWeek, EndWeek: p.EndWeek})
	}
	if doc.Weeks, err = weekRules(ctx, db, programID); err != nil {
		return nil, err
	}
	if doc.Weeks == nil {
		doc.Weeks = []domain.WeekRule{}
	}
	rows, err := db.Query(ctx, `select id, name, focus, session_type, weekday, estimated_minutes, is_leg_demanding, notes
		from workout_templates where program_id = $1 order by sort_order, created_at, id`, programID)
	doc.Templates, err = collect(rows, err, func(row pgx.Row) (domain.TemplateDocument, error) {
		var t domain.TemplateDocument
		return t, row.Scan(&t.ID, &t.Name, &t.Focus, &t.SessionType, &t.Weekday, &t.EstimatedMinutes, &t.IsLegDemanding, &t.Notes)
	})
	if err != nil {
		return nil, err
	}
	index := map[string]*domain.TemplateDocument{}
	for i := range doc.Templates {
		t := &doc.Templates[i]
		t.Exercises, t.Cardio = []domain.TemplateExerciseDocument{}, []domain.CardioBlockDocument{}
		index[*t.ID] = t
	}
	type exRow struct {
		template string
		e        domain.TemplateExerciseDocument
	}
	rows, err = db.Query(ctx, `select te.template_id, te.exercise_id, te.mobility_exercise_id, te.role, te.base_sets,
		te.base_reps_min, te.base_reps_max, te.duration_seconds, te.distance_meters, te.rest_seconds, te.per_side,
		te.from_week, te.to_week, te.notes
		from workout_template_exercises te join workout_templates t on t.id = te.template_id
		where t.program_id = $1 order by te.template_id, te.sort_order`, programID)
	exs, err := collect(rows, err, func(row pgx.Row) (exRow, error) {
		var x exRow
		e := &x.e
		return x, row.Scan(&x.template, &e.ExerciseID, &e.MobilityExerciseID, &e.Role, &e.BaseSets, &e.BaseRepsMin,
			&e.BaseRepsMax, &e.DurationSeconds, &e.DistanceMeters, &e.RestSeconds, &e.PerSide, &e.FromWeek, &e.ToWeek, &e.Notes)
	})
	if err != nil {
		return nil, err
	}
	for _, x := range exs {
		t := index[x.template]
		t.Exercises = append(t.Exercises, x.e)
	}
	type cRow struct {
		template string
		c        domain.CardioBlockDocument
	}
	rows, err = db.Query(ctx, `select c.template_id, c.from_week, c.to_week, c.modality, c.description, c.target_minutes,
		c.warmup_minutes, c.cooldown_minutes, c.repeats, c.work_seconds, c.recovery_seconds
		from cardio_prescriptions c join workout_templates t on t.id = c.template_id
		where t.program_id = $1 order by c.template_id, c.from_week, c.to_week, c.id`, programID)
	cs, err := collect(rows, err, func(row pgx.Row) (cRow, error) {
		var x cRow
		c := &x.c
		return x, row.Scan(&x.template, &c.FromWeek, &c.ToWeek, &c.Modality, &c.Description, &c.TargetMinutes,
			&c.WarmupMinutes, &c.CooldownMinutes, &c.Repeats, &c.WorkSeconds, &c.RecoverySeconds)
	})
	if err != nil {
		return nil, err
	}
	for _, x := range cs {
		t := index[x.template]
		t.Cardio = append(t.Cardio, x.c)
	}
	return doc, nil
}

type programDetailResponse struct {
	Program programDto        `json:"program"`
	Phases  []phaseDto        `json:"phases"`
	Weeks   []domain.WeekRule `json:"weeks"`
}

func programDetailByID(ctx context.Context, db DB, id string) (programDetailResponse, error) {
	var out programDetailResponse
	p, err := scanProgram(db.QueryRow(ctx, `select `+programColumns+` from training_programs where id = $1`, id))
	if err != nil {
		return out, err
	}
	out.Program = p
	if out.Phases, err = phases(ctx, db, id); err != nil {
		return out, err
	}
	if out.Weeks, err = weekRules(ctx, db, id); err != nil {
		return out, err
	}
	if out.Phases == nil {
		out.Phases = []phaseDto{}
	}
	if out.Weeks == nil {
		out.Weeks = []domain.WeekRule{}
	}
	return out, nil
}

// ── Access ──────────────────────────────────────────────────────────────────

type accessedProgram struct {
	programDto
	AthleteID   *string
	OwnerUserID *string
}

// accessProgram resolves a program the caller may read or edit: their athlete's program, or a library
// program they own. Anything else is 404. Athlete programs go through r.athlete, so a coach reading with
// X-Forge-Athlete sees the linked athlete's programs (and cannot write: r.athlete refuses the header).
func (s *Server) accessProgram(r *request, id string) (accessedProgram, error) {
	var ap accessedProgram
	err := s.db.QueryRow(r.Context(), `select athlete_id::text, owner_user_id::text from training_programs where id = $1`,
		id).Scan(&ap.AthleteID, &ap.OwnerUserID)
	if errors.Is(err, pgx.ErrNoRows) {
		return ap, notFound("Program")
	}
	if err != nil {
		return ap, err
	}
	u, err := r.authed()
	if err != nil {
		return ap, err
	}
	if ap.AthleteID == nil {
		if ap.OwnerUserID == nil || *ap.OwnerUserID != u.ID {
			return ap, notFound("Program")
		}
	} else {
		a, err := r.athlete(s.db)
		var fe *ForgeError
		if errors.As(err, &fe) && fe.Code == "onboarding_required" {
			return ap, notFound("Program")
		}
		if err != nil {
			return ap, err
		}
		if a.ID != *ap.AthleteID {
			return ap, notFound("Program")
		}
	}
	p, err := scanProgram(s.db.QueryRow(r.Context(), `select `+programColumns+` from training_programs where id = $1`, id))
	ap.programDto = p
	return ap, err
}

// scopeOf is the scope a copy of the program belongs to.
func (ap accessedProgram) scopeOf() programScope {
	return programScope{AthleteID: ap.AthleteID, OwnerUserID: ap.OwnerUserID, Status: "draft"}
}

// ── Routes ──────────────────────────────────────────────────────────────────

type blueprintSummaryDto struct {
	Key                 string   `json:"key"`
	Name                string   `json:"name"`
	Description         string   `json:"description"`
	DurationWeeks       int      `json:"durationWeeks"`
	StrengthDaysPerWeek int      `json:"strengthDaysPerWeek"`
	Goals               []string `json:"goals"`
}

func (s *Server) listBlueprints(r *request) (any, error) {
	if _, err := r.authed(); err != nil {
		return nil, err
	}
	out := []blueprintSummaryDto{}
	for _, key := range domain.BlueprintKeys() {
		bp, _ := domain.Blueprint(key)
		days := 0
		for _, t := range bp.Templates {
			if t.Type == "strength" {
				days++
			}
		}
		out = append(out, blueprintSummaryDto{key, bp.Name, bp.Description, bp.DurationWeeks, days, nonNil(bp.Goals)})
	}
	return out, nil
}

func (s *Server) programDocument(r *request) (any, error) {
	id, err := r.param("id")
	if err != nil {
		return nil, err
	}
	if _, err := s.accessProgram(r, id); err != nil {
		return nil, err
	}
	return loadDocument(r.Context(), s.db, id)
}

type saveProgramRequest struct {
	Document *domain.ProgramDocument `json:"document"`
	Today    string                  `json:"today"`
}

func decodeBody(r *request, v any) error {
	ct := r.Header.Get("Content-Type")
	if ct != "" && !strings.HasPrefix(strings.ToLower(ct), "application/json") {
		return fail("unsupported_media_type", "Expected application/json", 415)
	}
	raw, err := io.ReadAll(r.Body)
	if err != nil {
		var mb *http.MaxBytesError
		if errors.As(err, &mb) {
			return fail("request_error", "Request body is too large", 413)
		}
		return invalid("Unreadable body")
	}
	if err := json.Unmarshal(raw, v); err != nil {
		return programIssue("badShape", "The request body does not have the expected shape: "+err.Error())
	}
	return nil
}

func (s *Server) saveProgramDocument(r *request) (any, error) {
	id, err := r.param("id")
	if err != nil {
		return nil, err
	}
	if _, err := s.accessProgram(r, id); err != nil {
		return nil, err
	}
	var req saveProgramRequest
	if err := decodeBody(r, &req); err != nil {
		return nil, err
	}
	if req.Document == nil {
		return nil, programIssue("missingDocument", "The document is missing.")
	}
	if !domain.IsDate(req.Today) {
		return nil, programIssue("badToday", "today must be a yyyy-MM-dd date.")
	}
	doc := req.Document
	doc.Normalize()
	if is := domain.ValidateProgramDocument(doc); is != nil {
		return nil, invalidProgram(is)
	}
	u, err := r.authed()
	if err != nil {
		return nil, err
	}
	ctx := r.Context()
	return inTx(ctx, s.db, func(tx DB) (programDetailResponse, error) {
		var out programDetailResponse
		var status string
		var start *Date
		var cycle int
		if err := tx.QueryRow(ctx, `select status, start_date, cycle from training_programs where id = $1 for update`,
			id).Scan(&status, &start, &cycle); err != nil {
			return out, err
		}
		if err := checkExerciseRefs(ctx, tx, u.ID, doc); err != nil {
			return out, err
		}
		if err := writeDocument(ctx, tx, id, doc); err != nil {
			return out, err
		}
		if status == "active" && start != nil {
			if err := regenerateFuture(ctx, tx, id, cycle, *start, doc.DurationWeeks, Date(req.Today)); err != nil {
				return out, err
			}
		}
		return programDetailByID(ctx, tx, id)
	})
}

// checkExerciseRefs verifies that every referenced exercise is visible to the user.
func checkExerciseRefs(ctx context.Context, db DB, userID string, doc *domain.ProgramDocument) error {
	check := func(table string, ids map[string]bool, label string) error {
		if len(ids) == 0 {
			return nil
		}
		list := make([]string, 0, len(ids))
		for id := range ids {
			if !isUUID(id) {
				return programIssue("unknownExercise", "Unknown "+label+" id: "+truncate(id)+".", "id", truncate(id))
			}
			list = append(list, strings.ToLower(id))
		}
		rows, err := db.Query(ctx, `select id::text from `+table+` where id::text = any($1)
			and (owner_user_id is null or owner_user_id = $2)`, list, userID)
		found, err := collect(rows, err, func(row pgx.Row) (string, error) {
			var id string
			return id, row.Scan(&id)
		})
		if err != nil {
			return err
		}
		ok := map[string]bool{}
		for _, id := range found {
			ok[id] = true
		}
		for _, id := range list {
			if !ok[id] {
				return programIssue("unknownExercise", "Unknown "+label+" id: "+id+".", "id", id)
			}
		}
		return nil
	}
	exercises, mobility := map[string]bool{}, map[string]bool{}
	for _, t := range doc.Templates {
		for _, e := range t.Exercises {
			if e.ExerciseID != nil {
				exercises[*e.ExerciseID] = true
			}
			if e.MobilityExerciseID != nil {
				mobility[*e.MobilityExerciseID] = true
			}
		}
	}
	if err := check("exercises", exercises, "exercise"); err != nil {
		return err
	}
	return check("mobility_exercises", mobility, "mobility exercise")
}

func truncate(s string) string {
	if utf8.RuneCountInString(s) > 40 {
		return string([]rune(s)[:40]) + "…"
	}
	return s
}

// writeDocument replaces the content of an existing program with doc (already validated).
func writeDocument(ctx context.Context, tx DB, programID string, doc *domain.ProgramDocument) error {
	if _, err := tx.Exec(ctx, `update training_programs set name = $1, description = $2, goals = $3,
		duration_weeks = $4, updated_at = $5 where id = $6`, doc.Name, doc.Description, nonNil(doc.Goals),
		doc.DurationWeeks, now(), programID); err != nil {
		return err
	}
	if _, err := tx.Exec(ctx, `delete from training_weeks where program_id = $1`, programID); err != nil {
		return err
	}
	if _, err := tx.Exec(ctx, `delete from training_phases where program_id = $1`, programID); err != nil {
		return err
	}
	if err := insertPhasesAndWeeks(ctx, tx, programID, doc); err != nil {
		return err
	}
	rows, err := tx.Query(ctx, `select id::text from workout_templates where program_id = $1`, programID)
	existingIDs, err := collect(rows, err, func(row pgx.Row) (string, error) {
		var id string
		return id, row.Scan(&id)
	})
	if err != nil {
		return err
	}
	existing := map[string]bool{}
	for _, id := range existingIDs {
		existing[id] = true
	}
	keep := []string{}
	for i, t := range doc.Templates {
		if t.ID == nil {
			continue
		}
		id := strings.ToLower(*t.ID)
		if !existing[id] {
			return programIssue("foreignSession", "Session "+truncate(t.Name)+" refers to an id that does not belong to this program.", "sessionName", truncate(t.Name))
		}
		doc.Templates[i].ID = &id
		keep = append(keep, id)
	}
	if _, err := tx.Exec(ctx, `delete from workout_templates where program_id = $1 and id::text <> all($2)`,
		programID, keep); err != nil {
		return err
	}
	for i := range doc.Templates {
		t := &doc.Templates[i]
		var id string
		if t.ID != nil {
			id = *t.ID
			if _, err := tx.Exec(ctx, `update workout_templates set name = $1, focus = $2, session_type = $3, weekday = $4,
				sort_order = $5, estimated_minutes = $6, is_leg_demanding = $7, notes = $8, updated_at = $9 where id = $10`,
				t.Name, t.Focus, t.SessionType, t.Weekday, i, t.EstimatedMinutes, t.IsLegDemanding, t.Notes, now(), id); err != nil {
				return err
			}
			if _, err := tx.Exec(ctx, `delete from workout_template_exercises where template_id = $1`, id); err != nil {
				return err
			}
			if _, err := tx.Exec(ctx, `delete from cardio_prescriptions where template_id = $1`, id); err != nil {
				return err
			}
		} else {
			id = newID()
			if _, err := tx.Exec(ctx, `insert into workout_templates (id, program_id, name, focus, session_type, weekday,
				sort_order, estimated_minutes, is_leg_demanding, notes) values ($1, $2, $3, $4, $5, $6, $7, $8, $9, $10)`,
				id, programID, t.Name, t.Focus, t.SessionType, t.Weekday, i, t.EstimatedMinutes, t.IsLegDemanding, t.Notes); err != nil {
				return err
			}
		}
		if err := insertTemplateBody(ctx, tx, id, t); err != nil {
			return err
		}
	}
	return nil
}

// regenerateFuture rebuilds the pending sessions of the current cycle from today on: scheduled rows with
// no recorded session are deleted, then the slots of the new document dated today or later are created,
// except for (template, week) pairs that still have a row.
func regenerateFuture(ctx context.Context, tx DB, programID string, cycle int, start Date, durationWeeks int, today Date) error {
	if _, err := tx.Exec(ctx, `delete from scheduled_workouts sw where sw.program_id = $1 and sw.cycle = $2
		and sw.status = 'scheduled' and sw.scheduled_date >= $3
		and not exists (select 1 from workout_sessions x where x.scheduled_workout_id = sw.id)
		and not exists (select 1 from cardio_sessions x where x.scheduled_workout_id = sw.id)
		and not exists (select 1 from mobility_sessions x where x.scheduled_workout_id = sw.id)
		and not exists (select 1 from soccer_performance_sessions x where x.scheduled_workout_id = sw.id)`,
		programID, cycle, today); err != nil {
		return err
	}
	type pair struct {
		template string
		week     int
	}
	rows, err := tx.Query(ctx, `select template_id::text, week_number from scheduled_workouts
		where program_id = $1 and cycle = $2 and template_id is not null`, programID, cycle)
	pairs, err := collect(rows, err, func(row pgx.Row) (pair, error) {
		var p pair
		return p, row.Scan(&p.template, &p.week)
	})
	if err != nil {
		return err
	}
	have := map[pair]bool{}
	for _, p := range pairs {
		have[p] = true
	}
	byID, slots, err := cycleTemplates(ctx, tx, programID)
	if err != nil {
		return err
	}
	batch := &pgx.Batch{}
	for _, sl := range domain.GenerateSchedule(string(start), durationWeeks, slots) {
		if sl.Date < string(today) || have[pair{sl.TemplateID, sl.WeekNumber}] {
			continue
		}
		t := byID[sl.TemplateID]
		batch.Queue(`insert into scheduled_workouts (id, program_id, template_id, cycle, week_number, name_snapshot,
			session_type, scheduled_date, original_date, status) values ($1, $2, $3, $4, $5, $6, $7, $8, $8, 'scheduled')`,
			newID(), programID, sl.TemplateID, cycle, sl.WeekNumber, t.name, t.sessionType, Date(sl.Date))
	}
	return sendBatch(ctx, tx, batch)
}

func nameBody(r *request) (string, error) {
	f, err := r.body()
	if err != nil {
		return "", err
	}
	name := strings.TrimSpace(f.str("name", 0, 0))
	if n := utf8.RuneCountInString(name); len(*f.errs) == 0 && (n < 1 || n > 120) {
		f.fail("name", "Expected 1 to 120 characters")
	}
	return name, f.done()
}

// copyProgram deep-copies a program (phases, weeks, templates, exercises and cardio) into a scope.
func copyProgram(ctx context.Context, db DB, srcID, name string, sc programScope) (string, error) {
	return inTx(ctx, db, func(tx DB) (string, error) {
		doc, err := loadDocument(ctx, tx, srcID)
		if err != nil {
			return "", err
		}
		if name != "" {
			doc.Name = name
		}
		return insertProgram(ctx, tx, sc, doc)
	})
}

func programByID(ctx context.Context, db DB, id string) (programDto, error) {
	return scanProgram(db.QueryRow(ctx, `select `+programColumns+` from training_programs where id = $1`, id))
}

func (s *Server) duplicateProgram(r *request) (any, error) {
	id, err := r.param("id")
	if err != nil {
		return nil, err
	}
	ap, err := s.accessProgram(r, id)
	if err != nil {
		return nil, err
	}
	name, err := nameBody(r)
	if err != nil {
		return nil, err
	}
	p, err := inTx(r.Context(), s.db, func(tx DB) (programDto, error) {
		newID, err := copyProgram(r.Context(), tx, id, name, ap.scopeOf())
		if err != nil {
			return programDto{}, err
		}
		return programByID(r.Context(), tx, newID)
	})
	if err != nil {
		return nil, err
	}
	return created{p}, nil
}

func (s *Server) draftFromBlueprint(r *request) (any, error) {
	a, err := r.athlete(s.db)
	if err != nil {
		return nil, err
	}
	f, err := r.body()
	if err != nil {
		return nil, err
	}
	key := f.str("blueprintKey", 0, 80)
	if err := f.done(); err != nil {
		return nil, err
	}
	bp, ok := domain.Blueprint(key)
	if !ok {
		return nil, fail("unknown_program", "Unknown program", 400)
	}
	p, err := inTx(r.Context(), s.db, func(tx DB) (programDto, error) {
		id, err := importBlueprintAs(r.Context(), tx, bp, programScope{AthleteID: &a.ID, Status: "draft"})
		if err != nil {
			return programDto{}, err
		}
		return programByID(r.Context(), tx, id)
	})
	if err != nil {
		return nil, err
	}
	return created{p}, nil
}

func (s *Server) archiveProgram(r *request) (any, error) {
	id, err := r.param("id")
	if err != nil {
		return nil, err
	}
	ap, err := s.accessProgram(r, id)
	if err != nil {
		return nil, err
	}
	if ap.Status == "active" {
		return nil, conflict("program_active", "The active program cannot be archived: pause it or start another first.")
	}
	return scanProgram(s.db.QueryRow(r.Context(), `update training_programs set status = 'archived', updated_at = $1
		where id = $2 returning `+programColumns, now(), id))
}

// deleteProgram removes a draft that was never started, such as an AI program the
// athlete discards after the preview. Anything else is archived instead.
func (s *Server) deleteProgram(r *request) (any, error) {
	id, err := r.param("id")
	if err != nil {
		return nil, err
	}
	if _, err := s.accessProgram(r, id); err != nil {
		return nil, err
	}
	tag, err := s.db.Exec(r.Context(), `delete from training_programs p where p.id = $1 and p.status = 'draft'
		and not exists (select 1 from scheduled_workouts w where w.program_id = p.id)
		and not exists (select 1 from workout_sessions x where x.program_id = p.id)`, id)
	if err != nil {
		return nil, err
	}
	if tag.RowsAffected() == 0 {
		return nil, conflict("program_not_draft", "Only a draft that was never started can be deleted: archive it instead.")
	}
	return map[string]bool{"ok": true}, nil
}

// ── Coach library ───────────────────────────────────────────────────────────

func (s *Server) coachPrograms(r *request) (any, error) {
	u, err := r.coach(s.db)
	if err != nil {
		return nil, err
	}
	rows, err := s.db.Query(r.Context(), `select `+programColumns+` from training_programs
		where owner_user_id = $1 and athlete_id is null and status <> 'archived' order by created_at desc, id desc`, u.ID)
	out, err := collect(rows, err, scanProgram)
	if out == nil && err == nil {
		out = []programDto{}
	}
	return out, err
}

func (s *Server) createCoachProgram(r *request) (any, error) {
	u, err := r.coach(s.db)
	if err != nil {
		return nil, err
	}
	f, err := r.body()
	if err != nil {
		return nil, err
	}
	var key string
	var from *string
	if _, ok := f.m["blueprintKey"]; ok {
		key = f.str("blueprintKey", 1, 80)
	}
	if _, ok := f.m["fromProgramId"]; ok {
		from = f.nullableUUID("fromProgramId")
	}
	if err := f.done(); err != nil {
		return nil, err
	}
	if (key == "") == (from == nil) {
		return nil, invalid("Send exactly one of blueprintKey and fromProgramId")
	}
	ctx := r.Context()
	scope := programScope{OwnerUserID: &u.ID, Status: "draft"}
	p, err := inTx(ctx, s.db, func(tx DB) (programDto, error) {
		var id string
		if key != "" {
			bp, ok := domain.Blueprint(key)
			if !ok {
				return programDto{}, fail("unknown_program", "Unknown program", 400)
			}
			id, err = importBlueprintAs(ctx, tx, bp, scope)
		} else {
			if err := s.readableByCoach(ctx, tx, u.ID, *from); err != nil {
				return programDto{}, err
			}
			id, err = copyProgram(ctx, tx, *from, "", scope)
		}
		if err != nil {
			return programDto{}, err
		}
		return programByID(ctx, tx, id)
	})
	if err != nil {
		return nil, err
	}
	return created{p}, nil
}

// readableByCoach: the coach's own athlete program, their library, or a linked athlete's program.
func (s *Server) readableByCoach(ctx context.Context, db DB, userID, programID string) error {
	var athleteID, owner *string
	err := db.QueryRow(ctx, `select athlete_id::text, owner_user_id::text from training_programs where id = $1`,
		programID).Scan(&athleteID, &owner)
	if errors.Is(err, pgx.ErrNoRows) {
		return notFound("Program")
	}
	if err != nil {
		return err
	}
	if athleteID == nil {
		if owner != nil && *owner == userID {
			return nil
		}
		return notFound("Program")
	}
	if own, err := athleteForUser(ctx, db, userID); err != nil {
		return err
	} else if own != nil && own.ID == *athleteID {
		return nil
	}
	linked, err := coachLinked(ctx, db, userID, *athleteID)
	if err != nil {
		return err
	}
	if !linked {
		return notFound("Program")
	}
	return nil
}

func (s *Server) assignProgram(r *request) (any, error) {
	u, err := r.coach(s.db)
	if err != nil {
		return nil, err
	}
	athleteID, err := r.param("athleteId")
	if err != nil {
		return nil, err
	}
	f, err := r.body()
	if err != nil {
		return nil, err
	}
	libraryID := f.uuid("programId")
	start := f.date("start")
	if err := f.done(); err != nil {
		return nil, err
	}
	ctx := r.Context()
	linked, err := coachLinked(ctx, s.db, u.ID, athleteID)
	if err != nil {
		return nil, err
	}
	if !linked {
		return nil, notFound("Athlete")
	}
	var status string
	err = s.db.QueryRow(ctx, `select status from training_programs where id = $1 and athlete_id is null
		and owner_user_id = $2`, libraryID, u.ID).Scan(&status)
	if errors.Is(err, pgx.ErrNoRows) {
		return nil, notFound("Program")
	}
	if err != nil {
		return nil, err
	}
	if status == "archived" {
		return nil, conflict("program_archived", "An archived program cannot be assigned")
	}
	out, err := inTx(ctx, s.db, func(tx DB) (startProgramResponse, error) {
		id, err := copyProgram(ctx, tx, libraryID, "", programScope{AthleteID: &athleteID, SourceProgramID: &libraryID,
			AssignedBy: &u.ID, Status: "draft"})
		if err != nil {
			return startProgramResponse{}, err
		}
		return startProgram(ctx, tx, athleteID, id, start)
	})
	if err != nil {
		return nil, err
	}
	return out, nil
}
