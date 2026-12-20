package api

// AI program generation: the model answers with a simplified structure
// (aiProgram), the server turns it into a domain.ProgramDocument, validates it
// like PUT /api/programs/:id/document and stores it as a draft.

import (
	"context"
	"encoding/json"
	"errors"
	"fmt"
	"slices"

	"forge/server/domain"

	"github.com/jackc/pgx/v5"
)

// aiProgram is what the model returns. Every field is required by the JSON
// schema; 0 means "not set" for the optional numbers.
type aiProgram struct {
	Name          string       `json:"name"`
	Description   string       `json:"description"`
	DurationWeeks int          `json:"durationWeeks"`
	Phases        []aiPhase    `json:"phases"`
	DeloadWeeks   []int        `json:"deloadWeeks"`
	Templates     []aiTemplate `json:"templates"`
}

// aiPhase carries the weekly rules of every week it covers.
type aiPhase struct {
	Name                string   `json:"name"`
	Goals               []string `json:"goals"`
	StartWeek           int      `json:"startWeek"`
	EndWeek             int      `json:"endWeek"`
	MainSetsMin         int      `json:"mainSetsMin"`
	MainSetsMax         int      `json:"mainSetsMax"`
	MainRepsMin         int      `json:"mainRepsMin"`
	MainRepsMax         int      `json:"mainRepsMax"`
	RirMin              int      `json:"rirMin"`
	RirMax              int      `json:"rirMax"`
	AccessorySetsCap    int      `json:"accessorySetsCap"`
	CardioTargetMinutes int      `json:"cardioTargetMinutes"`
}

type aiTemplate struct {
	Name             string                   `json:"name"`
	Focus            string                   `json:"focus"`
	SessionType      string                   `json:"sessionType"`
	Weekday          int                      `json:"weekday"`
	EstimatedMinutes int                      `json:"estimatedMinutes"`
	IsLegDemanding   bool                     `json:"isLegDemanding"`
	Notes            string                   `json:"notes"`
	Exercises        []aiExercisePrescription `json:"exercises"`
	Cardio           []aiCardio               `json:"cardio"`
}

type aiExercisePrescription struct {
	ExerciseKey     string `json:"exerciseKey"`
	Role            string `json:"role"`
	Sets            int    `json:"sets"`
	RepsMin         int    `json:"repsMin"`
	RepsMax         int    `json:"repsMax"`
	DurationSeconds int    `json:"durationSeconds"`
	RestSeconds     int    `json:"restSeconds"`
	PerSide         bool   `json:"perSide"`
	Notes           string `json:"notes"`
}

type aiCardio struct {
	FromWeek      int    `json:"fromWeek"`
	ToWeek        int    `json:"toWeek"`
	Modality      string `json:"modality"`
	Description   string `json:"description"`
	TargetMinutes int    `json:"targetMinutes"`
}

const (
	aiMinWeeks = 4
	aiMaxWeeks = 12
)

// libEntry is an exercise the model may pick; Key is the seed key, or the id for custom ones.
type libEntry struct {
	Key      string   `json:"key"`
	ID       string   `json:"-"`
	Name     string   `json:"name"`
	Category string   `json:"category,omitempty"`
	Region   string   `json:"region,omitempty"`
	Load     string   `json:"loadType,omitempty"`
	Muscles  []string `json:"muscles,omitempty"`
	Zone     string   `json:"zone,omitempty"`
	Level    string   `json:"level,omitempty"`
}

type aiLibrary struct {
	Exercises []libEntry
	Mobility  []libEntry
}

// lookup resolves a key to a library id; mobility says which table it belongs to.
func (l aiLibrary) lookup(key string) (id string, mobility, ok bool) {
	for _, e := range l.Exercises {
		if e.Key == key {
			return e.ID, false, true
		}
	}
	for _, e := range l.Mobility {
		if e.Key == key {
			return e.ID, true, true
		}
	}
	return "", false, false
}

func (l aiLibrary) keys() []string {
	out := make([]string, 0, len(l.Exercises)+len(l.Mobility))
	for _, e := range l.Exercises {
		out = append(out, e.Key)
	}
	for _, e := range l.Mobility {
		if !slices.Contains(out, e.Key) {
			out = append(out, e.Key)
		}
	}
	return out
}

func loadAILibrary(ctx context.Context, db DB, userID string) (aiLibrary, error) {
	var lib aiLibrary
	rows, err := db.Query(ctx, `select coalesce(seed_key, id::text), id::text, name, category, body_region, load_type, primary_muscles
		from exercises where archived_at is null and (owner_user_id is null or owner_user_id = $1) order by name`, userID)
	lib.Exercises, err = collect(rows, err, func(row pgx.Row) (libEntry, error) {
		var e libEntry
		return e, row.Scan(&e.Key, &e.ID, &e.Name, &e.Category, &e.Region, &e.Load, &e.Muscles)
	})
	if err != nil {
		return lib, err
	}
	rows, err = db.Query(ctx, `select coalesce(seed_key, id::text), id::text, name, zone, level
		from mobility_exercises where archived_at is null and (owner_user_id is null or owner_user_id = $1) order by name`, userID)
	lib.Mobility, err = collect(rows, err, func(row pgx.Row) (libEntry, error) {
		var e libEntry
		return e, row.Scan(&e.Key, &e.ID, &e.Name, &e.Zone, &e.Level)
	})
	return lib, err
}

// programSchema is the strict JSON schema of aiProgram; exerciseKey is limited to the library's keys.
func programSchema(keys []string) map[string]any {
	str := map[string]any{"type": "string"}
	integer := map[string]any{"type": "integer"}
	boolean := map[string]any{"type": "boolean"}
	obj := func(props map[string]any) map[string]any {
		req := make([]string, 0, len(props))
		for k := range props {
			req = append(req, k)
		}
		slices.Sort(req)
		return map[string]any{"type": "object", "additionalProperties": false, "required": req, "properties": props}
	}
	arr := func(item map[string]any, max int) map[string]any {
		return map[string]any{"type": "array", "items": item, "description": fmt.Sprintf("At most %d items.", max)}
	}
	exercise := obj(map[string]any{
		"exerciseKey": map[string]any{"type": "string", "enum": keys},
		"role":        map[string]any{"type": "string", "enum": []string{"primary", "secondary", "accessory"}},
		"sets":        integer, "repsMin": integer, "repsMax": integer, "durationSeconds": integer, "restSeconds": integer,
		"perSide": boolean, "notes": str,
	})
	cardio := obj(map[string]any{
		"fromWeek": integer, "toWeek": integer, "description": str, "targetMinutes": integer,
		"modality": map[string]any{"type": "string", "enum": domain.Enums.CardioModalities},
	})
	template := obj(map[string]any{
		"name": str, "focus": str, "weekday": integer, "estimatedMinutes": integer, "isLegDemanding": boolean, "notes": str,
		"sessionType": map[string]any{"type": "string", "enum": []string{"strength", "conditioning", "mobility"}},
		"exercises":   arr(exercise, 40), "cardio": arr(cardio, 6),
	})
	phase := obj(map[string]any{
		"name": str, "goals": arr(str, 4), "startWeek": integer, "endWeek": integer,
		"mainSetsMin": integer, "mainSetsMax": integer, "mainRepsMin": integer, "mainRepsMax": integer,
		"rirMin": integer, "rirMax": integer, "accessorySetsCap": integer, "cardioTargetMinutes": integer,
	})
	return obj(map[string]any{
		"name": str, "description": str, "durationWeeks": integer,
		"phases": arr(phase, 4), "deloadWeeks": arr(integer, 6), "templates": arr(template, 10),
	})
}

func optInt(v int) *int {
	if v <= 0 {
		return nil
	}
	return &v
}

func optText(s string, max int) *string {
	if s = cutText(s, max); s == "" {
		return nil
	}
	return &s
}

// programDocument turns the model's structure into a ProgramDocument. Problems
// are returned as plain texts the model can act on. strengthDays is the number
// of strength sessions per week the athlete asked for.
func programDocument(p aiProgram, lib aiLibrary, strengthDays int, goals []string) (*domain.ProgramDocument, error) {
	n := p.DurationWeeks
	if n < aiMinWeeks || n > aiMaxWeeks {
		return nil, fmt.Errorf("durationWeeks must be between %d and %d", aiMinWeeks, aiMaxWeeks)
	}
	if len(p.Phases) == 0 {
		return nil, errors.New("at least one phase is needed")
	}
	doc := &domain.ProgramDocument{Name: cutText(p.Name, 120), Description: optText(p.Description, 2000),
		DurationWeeks: n, Goals: []string{}}
	for _, g := range goals {
		if g = cutText(g, 80); g != "" && len(doc.Goals) < 20 {
			doc.Goals = append(doc.Goals, g)
		}
	}
	for i, ph := range p.Phases {
		pg := []string{}
		for _, g := range ph.Goals {
			if g = cutText(g, 80); g != "" {
				pg = append(pg, g)
			}
		}
		doc.Phases = append(doc.Phases, domain.PhaseDocument{PhaseNumber: i + 1, Name: cutText(ph.Name, 80), Goals: pg,
			StartWeek: ph.StartWeek, EndWeek: ph.EndWeek})
	}
	for w := 1; w <= n; w++ {
		idx := slices.IndexFunc(p.Phases, func(ph aiPhase) bool { return w >= ph.StartWeek && w <= ph.EndWeek })
		if idx < 0 {
			return nil, fmt.Errorf("week %d is not covered by any phase; phases must be contiguous from week 1 to week %d", w, n)
		}
		ph := p.Phases[idx]
		wr := domain.WeekRule{WeekNumber: w, PhaseNumber: idx + 1, MainSetsMin: ph.MainSetsMin, MainSetsMax: ph.MainSetsMax,
			MainRepsMin: ph.MainRepsMin, MainRepsMax: ph.MainRepsMax, RirMin: ph.RirMin, RirMax: ph.RirMax,
			AccessorySetsCap: ph.AccessorySetsCap, CardioTargetMinutes: optInt(ph.CardioTargetMinutes)}
		if slices.Contains(p.DeloadWeeks, w) {
			wr.IsDeload = true
			wr.MainSetsMin, wr.MainSetsMax = max(1, (wr.MainSetsMin*6+9)/10), max(1, (wr.MainSetsMax*6+9)/10)
			wr.RirMin, wr.RirMax = min(10, wr.RirMin+2), min(10, wr.RirMax+2)
			wr.AccessorySetsCap = (wr.AccessorySetsCap + 1) / 2
			if wr.CardioTargetMinutes != nil {
				m := max(1, *wr.CardioTargetMinutes*7/10)
				wr.CardioTargetMinutes = &m
			}
		}
		doc.Weeks = append(doc.Weeks, wr)
	}
	strength := 0
	for i, t := range p.Templates {
		td := domain.TemplateDocument{Name: cutText(t.Name, 80), Focus: optText(t.Focus, 80), SessionType: t.SessionType,
			Weekday: t.Weekday, EstimatedMinutes: optInt(t.EstimatedMinutes), IsLegDemanding: t.IsLegDemanding,
			Notes: optText(t.Notes, 2000), Exercises: []domain.TemplateExerciseDocument{}, Cardio: []domain.CardioBlockDocument{}}
		if t.SessionType == "strength" {
			strength++
		}
		for j, e := range t.Exercises {
			id, mobility, ok := lib.lookup(e.ExerciseKey)
			if !ok {
				return nil, fmt.Errorf("template %d exercise %d: exerciseKey %q is not in the library", i+1, j+1, truncate(e.ExerciseKey))
			}
			te := domain.TemplateExerciseDocument{Role: e.Role, BaseSets: e.Sets, BaseRepsMin: optInt(e.RepsMin),
				BaseRepsMax: optInt(e.RepsMax), DurationSeconds: optInt(e.DurationSeconds), RestSeconds: optInt(e.RestSeconds),
				PerSide: e.PerSide, Notes: optText(e.Notes, 500)}
			if mobility {
				te.MobilityExerciseID = &id
			} else {
				te.ExerciseID = &id
			}
			td.Exercises = append(td.Exercises, te)
		}
		for _, c := range t.Cardio {
			td.Cardio = append(td.Cardio, domain.CardioBlockDocument{FromWeek: c.FromWeek, ToWeek: c.ToWeek, Modality: c.Modality,
				Description: cutText(c.Description, 500), TargetMinutes: optInt(c.TargetMinutes)})
		}
		doc.Templates = append(doc.Templates, td)
	}
	if strength != strengthDays {
		return nil, fmt.Errorf("the program needs exactly %d templates with sessionType strength (one per gym day), found %d", strengthDays, strength)
	}
	doc.Normalize()
	if is := domain.ValidateProgramDocument(doc); is != nil {
		return nil, errors.New(is.Text)
	}
	return doc, nil
}

func programTask() string {
	return "Design a training program for this athlete as one JSON object that follows the schema. Rules:\n" +
		"- durationWeeks between 4 and 12. phases: 1 to 4, contiguous, starting at week 1 and ending at durationWeeks, each with the weekly rules " +
		"(mainSetsMin/Max 1-20, mainRepsMin/Max 1-100, rirMin/Max 0-10 for the main lifts, accessorySetsCap 0-20, cardioTargetMinutes 0-1000, 0 = none). " +
		"Progress load or volume across phases. deloadWeeks: week numbers (1 to durationWeeks) that are lighter, usually every 4th week; the server derives the lighter rules.\n" +
		"- templates: one per training session of the week. Create exactly constraints.strengthSessionsPerWeek templates with sessionType strength (weekday 1 = Monday to 7 = Sunday, spread over the week, leg-heavy days not on consecutive days), " +
		"plus optional conditioning or mobility templates when the goals or cardio baseline justify them. estimatedMinutes 0 = unknown.\n" +
		"- Each strength template has 4 to 8 exercises: main lifts (role primary, then secondary) first, accessories last. Pick exerciseKey only from the library given; " +
		"sets 1-10, repsMin/repsMax 1-30 (0 for time-based work), durationSeconds only for time-based work (0 otherwise), restSeconds 0-600, perSide true for unilateral work.\n" +
		"- cardio blocks (only in strength or conditioning templates) cover a range of weeks (fromWeek to toWeek within 1..durationWeeks) with a modality, a short description and targetMinutes; empty list when none.\n" +
		"- Respect the athlete's injuryNotes, equipment wishes and time limits in request.notes: leave out movements that could aggravate an injury. " +
		"Suit the experience level and gymDaysPerWeek. Name and describe the program briefly. All texts short (a template name under 80 characters)."
}

func (s *Server) postAIProgram(r *request) (any, error) {
	u, a, err := s.aiPrepare(r)
	if err != nil {
		return nil, err
	}
	f, err := r.body()
	if err != nil {
		return nil, err
	}
	locale := aiLocale(f)
	var notes *string
	if _, ok := f.m["notes"]; ok {
		notes = f.nullableStr("notes", 500)
	}
	if err := f.done(); err != nil {
		return nil, err
	}
	release, err := s.aiReserve(r.Context(), u.ID)
	if err != nil {
		return nil, err
	}
	defer release()
	ctx, cancel := aiContext(r)
	defer cancel()

	lib, err := loadAILibrary(ctx, s.db, u.ID)
	if err != nil {
		return nil, err
	}
	profile, err := aiProfile(ctx, s.db, a)
	if err != nil {
		return nil, err
	}
	input := map[string]any{
		"athlete":     profile,
		"request":     map[string]any{"notes": blankToNull(notes)},
		"constraints": map[string]any{"strengthSessionsPerWeek": a.GymDaysPerWeek, "durationWeeks": "4 to 12"},
		"library":     map[string]any{"exercises": lib.Exercises, "mobility": lib.Mobility},
	}
	user, err := json.Marshal(input)
	if err != nil {
		return nil, err
	}
	g := s.cfg.Groq
	doc, err := aiGenerate(ctx, g, groqRequest{System: systemPrompt(locale, programTask()), User: string(user),
		SchemaName: "program", Schema: programSchema(lib.keys()), MaxTokens: 12000},
		func(raw string) (*domain.ProgramDocument, error) {
			var p aiProgram
			if err := json.Unmarshal([]byte(jsonObjectText(raw)), &p); err != nil {
				return nil, errors.New("it is not a JSON object with the requested fields")
			}
			return programDocument(p, lib, a.GymDaysPerWeek, a.Goals)
		})
	if err != nil {
		s.recordFailure(ctx, u.ID, "program")
		return nil, err
	}
	p, err := inTx(ctx, s.db, func(tx DB) (programDto, error) {
		if err := checkExerciseRefs(ctx, tx, u.ID, doc); err != nil {
			return programDto{}, err
		}
		id, err := insertProgram(ctx, tx, programScope{AthleteID: &a.ID, Status: "draft"}, doc)
		if err != nil {
			return programDto{}, err
		}
		if err := recordGeneration(ctx, tx, u.ID, "program"); err != nil {
			return programDto{}, err
		}
		return programByID(ctx, tx, id)
	})
	if err != nil {
		s.recordFailure(ctx, u.ID, "program")
		var fe *ForgeError
		if errors.As(err, &fe) && fe.Code == "invalid_program" {
			return nil, unavailable()
		}
		return nil, err
	}
	return created{p}, nil
}
