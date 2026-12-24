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
	"time"

	"forge/server/domain"

	"github.com/jackc/pgx/v5"
)

// aiProgram is what the model returns. Every field is required by the JSON
// schema; 0 means "not set" for the optional numbers.
type aiProgram struct {
	Name          string    `json:"name"`
	Description   string    `json:"description"`
	DurationWeeks int       `json:"durationWeeks"`
	Phases        []aiPhase `json:"phases"`
	DeloadWeeks   []int     `json:"deloadWeeks"`
	// MatchWeekdays are the days of matches or competitions the athlete mentions.
	MatchWeekdays []int        `json:"matchWeekdays"`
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
	// FromWeek and ToWeek limit the exercise to some weeks; 0 = the whole program.
	FromWeek int    `json:"fromWeek"`
	ToWeek   int    `json:"toWeek"`
	Notes    string `json:"notes"`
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
	// Secondary muscles get about half the work of a set.
	Secondary []string `json:"secondaryMuscles,omitempty"`
	PerSide   bool     `json:"unilateral,omitempty"`
	Zone      string   `json:"zone,omitempty"`
	Level     string   `json:"level,omitempty"`
	// Impact is the landing stress of plyometrics (low, moderate, high).
	Impact string `json:"impact,omitempty"`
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

// byID indexes the strength exercises by library id.
func (l aiLibrary) byID() map[string]libEntry {
	out := make(map[string]libEntry, len(l.Exercises))
	for _, e := range l.Exercises {
		out[e.ID] = e
	}
	return out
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
	impact := map[string]string{}
	for _, s := range domain.ExerciseSeeds {
		impact[s.Key] = s.Impact
	}
	rows, err := db.Query(ctx, `select coalesce(seed_key, id::text), id::text, name, category, body_region, load_type, primary_muscles, secondary_muscles, is_unilateral
		from exercises where archived_at is null and (owner_user_id is null or owner_user_id = $1) order by name`, userID)
	lib.Exercises, err = collect(rows, err, func(row pgx.Row) (libEntry, error) {
		var e libEntry
		err := row.Scan(&e.Key, &e.ID, &e.Name, &e.Category, &e.Region, &e.Load, &e.Muscles, &e.Secondary, &e.PerSide)
		e.Impact = impact[e.Key]
		return e, err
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
		"perSide": boolean, "fromWeek": integer, "toWeek": integer, "notes": str,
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
		"phases": arr(phase, 4), "deloadWeeks": arr(integer, 6), "matchWeekdays": arr(integer, 7), "templates": arr(template, 10),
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

// coverDeloads extends each phase over the deload weeks right after it when no phase
// covers them: models often leave those weeks out of the phases.
func coverDeloads(p aiProgram) []aiPhase {
	out := slices.Clone(p.Phases)
	covered := func(w int) bool {
		return slices.ContainsFunc(out, func(ph aiPhase) bool { return w >= ph.StartWeek && w <= ph.EndWeek })
	}
	for i := range out {
		for w := out[i].EndWeek + 1; w <= p.DurationWeeks && slices.Contains(p.DeloadWeeks, w) && !covered(w); w++ {
			out[i].EndWeek = w
		}
	}
	return out
}

// trainingPhase is idx, or the nearest phase (earlier first) with a week that is not a deload.
func trainingPhase(p aiProgram, idx int) int {
	trains := func(i int) bool {
		for w := p.Phases[i].StartWeek; w <= min(p.Phases[i].EndWeek, aiMaxWeeks); w++ {
			if !slices.Contains(p.DeloadWeeks, w) {
				return true
			}
		}
		return false
	}
	for i := idx; i >= 0; i-- {
		if trains(i) {
			return i
		}
	}
	for i := idx + 1; i < len(p.Phases); i++ {
		if trains(i) {
			return i
		}
	}
	return idx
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
	p.Phases = coverDeloads(p)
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
		deload := slices.Contains(p.DeloadWeeks, w)
		ph := p.Phases[idx]
		if deload {
			// A phase made only of deload weeks already carries light rules: deload from the
			// training phase next to it, or the week would be lightened twice.
			ph = p.Phases[trainingPhase(p, idx)]
		}
		wr := domain.WeekRule{WeekNumber: w, PhaseNumber: idx + 1, MainSetsMin: ph.MainSetsMin, MainSetsMax: ph.MainSetsMax,
			MainRepsMin: ph.MainRepsMin, MainRepsMax: ph.MainRepsMax, RirMin: ph.RirMin, RirMax: ph.RirMax,
			AccessorySetsCap: ph.AccessorySetsCap, CardioTargetMinutes: optInt(ph.CardioTargetMinutes)}
		if deload {
			wr.IsDeload = true
			wr.MainSetsMin, wr.MainSetsMax = max(1, (wr.MainSetsMin*6+9)/10), max(1, (wr.MainSetsMax*6+9)/10)
			wr.RirMin, wr.RirMax = max(wr.RirMin, min(5, wr.RirMin+2)), max(wr.RirMax, min(5, wr.RirMax+2))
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
				PerSide: e.PerSide, FromWeek: optInt(e.FromWeek), ToWeek: optInt(e.ToWeek), Notes: optText(e.Notes, 500)}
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
	return `Design the training program a good coach would give this athlete, as one JSON object that follows the schema. Write every field of the schema in every object, also when it is 0, false, "" or [] (durationSeconds, notes, cardio...): an answer with a missing field is discarded.

How the app applies your numbers (plan with this, not with the raw values):
- role primary: sets, reps and RIR come from the phase (mainSetsMin, mainReps, rir); the exercise's own sets and reps are ignored. Use it for 1 or 2 big lifts per session that suit the phase's reps.
- role secondary: the exercise's own reps; sets are the lower of its sets and mainSetsMin.
- role accessory: the exercise's own sets (capped by accessorySetsCap) and reps. Isolation, calves, core and prehab are accessories.
- RIR always comes from the phase.

Structure:
- durationWeeks: 8 to 12, unless request.notes asks for another length (4 to 12 allowed).
- phases: 2 to 4, contiguous, from week 1 to durationWeeks. Every week belongs to a phase, deload weeks too (e.g. weeks 1-4 and 5-8 with deloadWeeks 4 and 8). Each later phase must progress: more sets, or fewer reps with a lower RIR. Typical for strength: 8-10 reps, then 6-8, then 4-6; for hypertrophy: 8-12 reps adding sets, RIR 3 going down to 1. Start easier (RIR 3-4) for beginner or returning athletes.
- mainSetsMin 3 or 4 and mainSetsMax at most one more. accessorySetsCap 3 or 4.
- deloadWeeks: every 4th to 6th week. Never make a phase for a deload: the server lightens those weeks from the phase they are in.
- cardioTargetMinutes: weekly cardio that fits the goals and baseline, 0 for none.

Weekly plan:
- Exactly constraints.strengthSessionsPerWeek templates with sessionType strength, weekday 1 = Monday to 7 = Sunday. Default splits (adapt for priorities and time): 1 to 3 days full body, 4 days upper/lower, 5 or more combine splits. Respect competitionWeekday (ISO, 0 means none), avoid strength on that day and heavy leg work the day before. Respect priorities.equipment and preferences. When separatePowerAndEndurance is true, schedule them separately where feasible.
- Every major muscle group (quads, hamstrings, glutes, chest, back, shoulders) on at least 2 days when available (once for one gym day) and within constraints.weeklySetsPerMuscle. Count a set as 1 for the library's muscles and 0.5 for secondaryMuscles. Back gets at least as many sets as chest. Include a squat, a hip hinge, a horizontal push, a vertical or incline push, a horizontal pull and a vertical pull every week.
- Each strength session: usually 5 to 7 exercises, fewer for short sessions, compounds first, then accessories. On upper/lower splits keep arm work on upper days and calves and adductors on lower days. No filler: every exercise must serve the goals or the weekly volume. No exercise twice in a session; vary the exercises between the two days of a muscle.
- With constraints.maxSessionMinutes, every session must fit: minutes = sum of sets x (40 s of work, double per side, + rest) / 60, plus cardio. Use fewer exercises, shorter rests and full-body sessions.
- Leave at least one day between leg-heavy sessions (Sunday and Monday are consecutive). Trap bar deadlift, squats and leg press are leg work wherever they appear.
- matchWeekdays: weekdays of matches, games or competitions mentioned in request.notes, else empty. No leg-heavy session on a match day or the day before.
- Soccer: every week include hamstring strength (nordic or leg curl), adductors (Copenhagen) and calves.
- Optional conditioning or mobility templates only when the goals or cardio baseline justify them, and not so many that no rest day is left.

Exercises:
- exerciseKey only from the library. sets 2-5. repsMin/repsMax always set, also for primary (0 only for time-based work): secondary 6-12, accessories 8-15, calves and core 10-20; durationSeconds only for time-based work, else 0. Rest: 120-180 s for primary, 90-120 for secondary, 45-75 for accessories. perSide true for unilateral work.
- fromWeek/toWeek 0 = the whole program. Use them to replace an exercise by a harder one in a later phase, mainly plyometrics.
- The library has no sprints or Olympic lifts: do not promise work it cannot deliver.

Plyometrics (library category plyometric):
- Always include them when request.notes asks for plyometrics, jumps, power or explosiveness; also for the goals performance or soccer, unless request.notes or athlete.injuryNotes advise against it. Not needed for other goals.
- 1 or 2 sessions per week on non-consecutive days, 2 or 3 exercises per session, first in a strength session, when fresh; never a separate day for them. Not on a match day or the day before.
- role accessory, 2-4 sets of 3-6 reps (pogos and line hops 8-12), rest 60-90 s for low impact and 90-150 s for the rest. Quality over fatigue: total lower-body contacts per session (sets x reps, double when perSide) within constraints.maxPlyometricContacts.
- At least 3 different plyometric exercises in the program and 30 or more contacts per jump session, e.g. pogo_jumps 3x10 + box_jump 3x5 in phase 1 (toWeek = its last week), then low_hurdle_hops 3x6 + countermovement_jump 3x5 (fromWeek = first week of phase 2).
- Progress by impact: low first, moderate once landings are solid. High impact never for beginners, and only from week 5 for returning athletes. Combine a vertical, a horizontal or lateral, and for upper days a throw or explosive push-up.
- They add no muscle volume: keep the strength work for the weekly sets.
- box_jump, drop_jump, low_hurdle_hops and med_ball_* need equipment: use them only if the athlete may have it at a gym and did not say otherwise.
- Cardio blocks (only in strength or conditioning templates): fromWeek to toWeek within the program, a modality, a short description and targetMinutes; empty when none.
- estimatedMinutes 0 and isLegDemanding false are fine: the server computes both.

request.notes has priority: respect equipment, time limits, fixed days and dislikes. Leave out movements that could aggravate athlete.injuryNotes. ` +
		`Names short and in plain words (under 80 characters); in description say in 2 or 3 sentences how the weeks are organised and why. Before answering, add up the weekly sets per muscle and fix what is missing.`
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
	brief := aiBrief{GymDays: a.GymDaysPerWeek, Goals: a.Goals, Experience: a.ExperienceLevel}
	if notes != nil {
		brief.Notes = *notes
	}
	prefs, _ := profile["priorities"].(*preferences)
	if prefs != nil {
		brief.Notes = fmt.Sprintf("%d min. %s", prefs.Minutes, brief.Notes)
		brief.Goals = nil
		if prefs.Size >= max(prefs.Strength, prefs.Power, prefs.Endurance) {
			brief.Goals = []string{"hypertrophy"}
		}
	}
	constraints := map[string]any{"strengthSessionsPerWeek": a.GymDaysPerWeek,
		"weeklySetsPerMuscle":   fmt.Sprintf("%.0f to 18", brief.minWeeklySets()),
		"maxPlyometricContacts": brief.maxContacts()}
	if m := brief.maxMinutes(); m > 0 {
		constraints["maxSessionMinutes"] = m
	}
	if prefs != nil {
		constraints["competitionWeekday"] = prefs.Match
		constraints["maxSessionMinutes"] = prefs.Minutes
		constraints["prioritizeHeavyLifts"] = prefs.Strength > prefs.Size
		constraints["separatePowerAndEndurance"] = prefs.Power > 0 && prefs.Endurance > 0
	}
	input := map[string]any{
		"athlete":     profile,
		"request":     map[string]any{"notes": blankToNull(notes)},
		"constraints": constraints,
		"library":     map[string]any{"exercises": lib.Exercises, "mobility": lib.Mobility},
	}
	user, err := json.Marshal(input)
	if err != nil {
		return nil, err
	}
	g := s.cfg.Groq
	// Best structurally valid answer so far: training issues ask for a correction, but
	// never make the generation fail.
	var best *domain.ProgramDocument
	var bestIssues []string
	// Leave time to store the best answer when the model runs out of it.
	modelCtx, stop := context.WithTimeout(ctx, aiBudget-5*time.Second)
	defer stop()
	doc, err := aiGenerate(modelCtx, g, groqRequest{System: systemPrompt(locale, programTask()), User: string(user),
		SchemaName: "program", Schema: programSchema(lib.keys()), MaxTokens: 16000, Reasoning: "medium", Attempts: 3},
		func(raw string) (*domain.ProgramDocument, error) {
			var p aiProgram
			if err := json.Unmarshal([]byte(jsonObjectText(raw)), &p); err != nil {
				return nil, errors.New("it is not a JSON object with the requested fields")
			}
			doc, err := programDocument(p, lib, a.GymDaysPerWeek, a.Goals)
			if err != nil {
				return nil, err
			}
			finishProgram(doc, lib)
			if prefs != nil {
				for _, t := range doc.Templates {
					for _, w := range doc.Weeks {
						if sessionMinutes(t, w) > prefs.Minutes {
							return nil, fmt.Errorf("week %d exceeds the %d minute budget", w.WeekNumber, prefs.Minutes)
						}
						if prefs.Match > 0 && t.Weekday == dayBefore(prefs.Match) && legSets(t, lib.byID(), w) >= heavyLegSets {
							return nil, fmt.Errorf("move hard leg work away from competition on day %d", prefs.Match)
						}
					}
					if t.EstimatedMinutes != nil && *t.EstimatedMinutes > prefs.Minutes {
						return nil, fmt.Errorf("shorten sessions to %d minutes", prefs.Minutes)
					}
					if prefs.Match == t.Weekday && t.SessionType == "strength" {
						return nil, fmt.Errorf("avoid competition day %d", prefs.Match)
					}
				}
				if prefs.Match > 0 {
					p.MatchWeekdays = []int{prefs.Match}
				}
			}
			issues := programIssues(doc, lib, brief, p.MatchWeekdays)
			if best == nil || len(issues) < len(bestIssues) {
				best, bestIssues = doc, issues
			}
			if len(issues) > 0 {
				return nil, issuesError(issues)
			}
			return doc, nil
		})
	if err != nil && best != nil {
		doc, err = best, nil
	}
	if best != nil {
		s.log.Info("ai program reviewed", "open_issues", len(bestIssues))
	}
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
		if err := remember(ctx, tx, a.ID, "plan", id, map[string]any{"version": 1, "papers": profile["reviewedEvidence"], "constraints": constraints, "warnings": len(bestIssues), "priorities": prefs}); err != nil {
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
