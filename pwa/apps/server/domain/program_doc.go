package domain

import (
	"fmt"
	"slices"
	"strings"
	"unicode/utf8"
)

// The editable form of a program (see ProgramDocument in packages/domain/src/api.ts).

type ProgramDocument struct {
	Name          string             `json:"name"`
	Description   *string            `json:"description"`
	Goals         []string           `json:"goals"`
	DurationWeeks int                `json:"durationWeeks"`
	Phases        []PhaseDocument    `json:"phases"`
	Weeks         []WeekRule         `json:"weeks"`
	Templates     []TemplateDocument `json:"templates"`
}

type PhaseDocument struct {
	PhaseNumber int      `json:"phaseNumber"`
	Name        string   `json:"name"`
	Goals       []string `json:"goals"`
	StartWeek   int      `json:"startWeek"`
	EndWeek     int      `json:"endWeek"`
}

type TemplateDocument struct {
	ID               *string                    `json:"id"`
	Name             string                     `json:"name"`
	Focus            *string                    `json:"focus"`
	SessionType      string                     `json:"sessionType"`
	Weekday          int                        `json:"weekday"`
	EstimatedMinutes *int                       `json:"estimatedMinutes"`
	IsLegDemanding   bool                       `json:"isLegDemanding"`
	Notes            *string                    `json:"notes"`
	Exercises        []TemplateExerciseDocument `json:"exercises"`
	Cardio           []CardioBlockDocument      `json:"cardio"`
	// SeedKey is the blueprint key when imported from a built-in program; not part of the API.
	SeedKey *string `json:"-"`
}

type TemplateExerciseDocument struct {
	ExerciseID         *string `json:"exerciseId"`
	MobilityExerciseID *string `json:"mobilityExerciseId"`
	Role               string  `json:"role"`
	BaseSets           int     `json:"baseSets"`
	BaseRepsMin        *int    `json:"baseRepsMin"`
	BaseRepsMax        *int    `json:"baseRepsMax"`
	DurationSeconds    *int    `json:"durationSeconds"`
	DistanceMeters     *int    `json:"distanceMeters"`
	RestSeconds        *int    `json:"restSeconds"`
	PerSide            bool    `json:"perSide"`
	FromWeek           *int    `json:"fromWeek"`
	ToWeek             *int    `json:"toWeek"`
	Notes              *string `json:"notes"`
}

type CardioBlockDocument struct {
	FromWeek        int    `json:"fromWeek"`
	ToWeek          int    `json:"toWeek"`
	Modality        string `json:"modality"`
	Description     string `json:"description"`
	TargetMinutes   *int   `json:"targetMinutes"`
	WarmupMinutes   *int   `json:"warmupMinutes"`
	CooldownMinutes *int   `json:"cooldownMinutes"`
	Repeats         *int   `json:"repeats"`
	WorkSeconds     *int   `json:"workSeconds"`
	RecoverySeconds *int   `json:"recoverySeconds"`
}

const (
	MaxTemplates         = 20
	MaxExercisesPerTempl = 40
	MaxCardioPerTemplate = 60
	MaxProgramWeeks      = 104
)

// Normalize trims texts and turns blank optional texts into nil, so what is
// stored (and read back) is canonical.
func (d *ProgramDocument) Normalize() {
	d.Name = strings.TrimSpace(d.Name)
	d.Description = blank(d.Description)
	d.Goals = cleanList(d.Goals)
	for i := range d.Phases {
		p := &d.Phases[i]
		p.Name = strings.TrimSpace(p.Name)
		p.Goals = cleanList(p.Goals)
	}
	for i := range d.Weeks {
		d.Weeks[i].Notes = blank(d.Weeks[i].Notes)
	}
	for i := range d.Templates {
		t := &d.Templates[i]
		t.Name = strings.TrimSpace(t.Name)
		t.Focus = blank(t.Focus)
		t.Notes = blank(t.Notes)
		if t.Exercises == nil {
			t.Exercises = []TemplateExerciseDocument{}
		}
		if t.Cardio == nil {
			t.Cardio = []CardioBlockDocument{}
		}
		for j := range t.Exercises {
			t.Exercises[j].Notes = blank(t.Exercises[j].Notes)
		}
		for j := range t.Cardio {
			t.Cardio[j].Description = strings.TrimSpace(t.Cardio[j].Description)
		}
	}
}

func blank(s *string) *string {
	if s == nil {
		return nil
	}
	t := strings.TrimSpace(*s)
	if t == "" {
		return nil
	}
	return &t
}

func cleanList(in []string) []string {
	out := []string{}
	for _, s := range in {
		if s = strings.TrimSpace(s); s != "" {
			out = append(out, s)
		}
	}
	return out
}

// Issue is one validation problem of a program document: a stable code with
// its parameters (the web app localizes them, see editorIssue* messages) and
// an English text for logs and API clients.
//
// Context params locate the problem: session (1-based index) + sessionName,
// exercise / block (1-based within the session), week, phase.
type Issue struct {
	Code   string         `json:"code"`
	Params map[string]any `json:"params"`
	Text   string         `json:"-"`
}

func (i *Issue) Error() string { return i.Text }

func issue(code, text string, kv ...any) *Issue {
	p := map[string]any{}
	for k := 0; k+1 < len(kv); k += 2 {
		p[kv[k].(string)] = kv[k+1]
	}
	return &Issue{Code: code, Params: p, Text: text}
}

// at adds context params and prefixes the text.
func (i *Issue) at(prefix string, kv ...any) *Issue {
	if i == nil {
		return nil
	}
	for k := 0; k+1 < len(kv); k += 2 {
		i.Params[kv[k].(string)] = kv[k+1]
	}
	i.Text = prefix + i.Text
	return i
}

// ValidateProgramDocument checks the structure of a document and returns the
// first problem, or nil when it is valid. Whether the referenced exercises
// exist is checked by the caller against the database. Call Normalize first.
func ValidateProgramDocument(d *ProgramDocument) *Issue {
	if n := utf8.RuneCountInString(d.Name); n < 1 || n > 120 {
		return issue("nameLength", "The program name must have 1 to 120 characters.")
	}
	if d.Description != nil && utf8.RuneCountInString(*d.Description) > 2000 {
		return issue("descriptionLength", "The description is too long (max 2000 characters).")
	}
	if is := goalsProblem(d.Goals); is != nil {
		return is.at("The program: ")
	}
	n := d.DurationWeeks
	if n < 1 || n > MaxProgramWeeks {
		return issue("durationRange", fmt.Sprintf("The duration must be between 1 and %d weeks.", MaxProgramWeeks), "max", MaxProgramWeeks)
	}
	if is := validatePhases(d, n); is != nil {
		return is
	}
	if is := validateWeeks(d, n); is != nil {
		return is
	}
	return validateTemplates(d, n)
}

func goalsProblem(goals []string) *Issue {
	if len(goals) > 20 {
		return issue("tooManyGoals", "too many goals (max 20).", "max", 20)
	}
	for _, g := range goals {
		if utf8.RuneCountInString(g) > 80 {
			return issue("goalTooLong", "a goal is longer than 80 characters.", "max", 80)
		}
	}
	return nil
}

func validatePhases(d *ProgramDocument, n int) *Issue {
	if len(d.Phases) == 0 {
		return issue("noPhases", "The program needs at least one phase.")
	}
	if len(d.Phases) > n {
		return issue("tooManyPhases", "There are more phases than weeks.")
	}
	seen := map[int]bool{}
	for _, p := range d.Phases {
		if p.PhaseNumber < 1 {
			return issue("phaseNumberStart", "Phase numbers start at 1.")
		}
		if seen[p.PhaseNumber] {
			return issue("phaseNumberRepeated", fmt.Sprintf("Phase number %d is used more than once.", p.PhaseNumber), "phase", p.PhaseNumber)
		}
		seen[p.PhaseNumber] = true
		if k := utf8.RuneCountInString(p.Name); k < 1 || k > 80 {
			return issue("phaseName", fmt.Sprintf("Phase %d needs a name of 1 to 80 characters.", p.PhaseNumber), "phase", p.PhaseNumber)
		}
		if is := goalsProblem(p.Goals); is != nil {
			return is.at(fmt.Sprintf("Phase %d: ", p.PhaseNumber), "phase", p.PhaseNumber)
		}
		if p.StartWeek < 1 || p.EndWeek < p.StartWeek || p.EndWeek > n {
			return issue("phaseRange", fmt.Sprintf("Phase %d has an invalid week range (%d to %d); it must lie within weeks 1 to %d.",
				p.PhaseNumber, p.StartWeek, p.EndWeek, n), "phase", p.PhaseNumber, "from", p.StartWeek, "to", p.EndWeek, "max", n)
		}
	}
	sorted := slices.Clone(d.Phases)
	slices.SortFunc(sorted, func(a, b PhaseDocument) int { return a.StartWeek - b.StartWeek })
	next := 1
	for _, p := range sorted {
		switch {
		case p.StartWeek < next:
			return issue("phaseOverlap", fmt.Sprintf("Phase %d overlaps the previous phase at week %d.", p.PhaseNumber, p.StartWeek),
				"phase", p.PhaseNumber, "week", p.StartWeek)
		case p.StartWeek > next:
			return issue("weeksUncovered", fmt.Sprintf("Weeks %d to %d are not covered by any phase.", next, p.StartWeek-1),
				"from", next, "to", p.StartWeek-1)
		}
		next = p.EndWeek + 1
	}
	if next <= n {
		return issue("weeksUncovered", fmt.Sprintf("Weeks %d to %d are not covered by any phase.", next, n), "from", next, "to", n)
	}
	return nil
}

func validateWeeks(d *ProgramDocument, n int) *Issue {
	phases := map[int]bool{}
	for _, p := range d.Phases {
		phases[p.PhaseNumber] = true
	}
	seen := map[int]bool{}
	for _, w := range d.Weeks {
		wk := w.WeekNumber
		if wk < 1 || wk > n {
			return issue("weekOutside", fmt.Sprintf("Week %d is outside 1 to %d.", wk, n), "week", wk, "max", n)
		}
		if seen[wk] {
			return issue("weekRepeated", fmt.Sprintf("Week %d appears more than once.", wk), "week", wk)
		}
		seen[wk] = true
		if !phases[w.PhaseNumber] {
			return issue("weekUnknownPhase", fmt.Sprintf("Week %d refers to phase %d, which does not exist.", wk, w.PhaseNumber),
				"week", wk, "phase", w.PhaseNumber)
		}
		var is *Issue
		switch {
		case w.MainSetsMin < 1 || w.MainSetsMax < w.MainSetsMin || w.MainSetsMax > 20:
			is = issue("weekSets", "main sets must satisfy 1 <= min <= max <= 20.", "max", 20)
		case w.MainRepsMin < 1 || w.MainRepsMax < w.MainRepsMin || w.MainRepsMax > 100:
			is = issue("weekReps", "main reps must satisfy 1 <= min <= max <= 100.", "max", 100)
		case w.RirMin < 0 || w.RirMax < w.RirMin || w.RirMax > 10:
			is = issue("weekRir", "RIR must satisfy 0 <= min <= max <= 10.", "max", 10)
		case w.AccessorySetsCap < 0 || w.AccessorySetsCap > 20:
			is = issue("weekAccessoryCap", "the accessory sets cap must be between 0 and 20.", "max", 20)
		case w.CardioTargetMinutes != nil && (*w.CardioTargetMinutes < 0 || *w.CardioTargetMinutes > 1000):
			is = issue("weekCardio", "the cardio target must be between 0 and 1000 minutes.", "max", 1000)
		case w.Notes != nil && utf8.RuneCountInString(*w.Notes) > 1000:
			is = issue("notesTooLong", "the notes are too long.", "max", 1000)
		}
		if is != nil {
			return is.at(fmt.Sprintf("Week %d: ", wk), "week", wk)
		}
	}
	for wk := 1; wk <= n; wk++ {
		if !seen[wk] {
			return issue("weekMissing", fmt.Sprintf("Week %d is missing: weeks must be numbered 1 to %d, each once.", wk, n), "week", wk, "max", n)
		}
	}
	return nil
}

func inRange(v *int, lo, hi int) bool { return v == nil || *v >= lo && *v <= hi }

func validateTemplates(d *ProgramDocument, n int) *Issue {
	if len(d.Templates) < 1 || len(d.Templates) > MaxTemplates {
		return issue("sessionCount", fmt.Sprintf("A program needs 1 to %d sessions.", MaxTemplates), "max", MaxTemplates)
	}
	ids := map[string]bool{}
	for i, t := range d.Templates {
		if is := validateTemplate(t, n, ids); is != nil {
			label := fmt.Sprintf("Session %d", i+1)
			if t.Name != "" {
				label += fmt.Sprintf(" (%s)", t.Name)
			}
			return is.at(label+": ", "session", i+1, "sessionName", t.Name)
		}
	}
	return nil
}

func validateTemplate(t TemplateDocument, n int, ids map[string]bool) *Issue {
	if t.ID != nil {
		if ids[*t.ID] {
			return issue("sessionIdRepeated", "the session id is repeated.")
		}
		ids[*t.ID] = true
	}
	if k := utf8.RuneCountInString(t.Name); k < 1 || k > 80 {
		return issue("sessionName", "the name must have 1 to 80 characters.", "max", 80)
	}
	if t.Focus != nil && utf8.RuneCountInString(*t.Focus) > 80 {
		return issue("sessionFocus", "the focus is too long (max 80 characters).", "max", 80)
	}
	if t.Notes != nil && utf8.RuneCountInString(*t.Notes) > 2000 {
		return issue("notesTooLong", "the notes are too long.", "max", 2000)
	}
	if !slices.Contains(Enums.SessionTypes, t.SessionType) {
		return issue("sessionType", "unknown session type.")
	}
	if t.Weekday < 1 || t.Weekday > 7 {
		return issue("sessionWeekday", "the weekday must be between 1 (Monday) and 7 (Sunday).")
	}
	if !inRange(t.EstimatedMinutes, 1, 600) {
		return issue("sessionMinutes", "the estimated minutes must be between 1 and 600.", "max", 600)
	}
	if t.SessionType == "strength" && len(t.Exercises) == 0 {
		return issue("strengthNeedsExercise", "a strength session needs at least one exercise.")
	}
	if len(t.Exercises) > MaxExercisesPerTempl {
		return issue("tooManyExercises", fmt.Sprintf("at most %d exercises.", MaxExercisesPerTempl), "max", MaxExercisesPerTempl)
	}
	for j, e := range t.Exercises {
		if is := validateExercise(e, n); is != nil {
			return is.at(fmt.Sprintf("exercise %d: ", j+1), "exercise", j+1)
		}
	}
	if len(t.Cardio) > 0 && t.SessionType != "conditioning" && t.SessionType != "strength" {
		return issue("cardioNotAllowed", "only strength and conditioning sessions can have cardio blocks.")
	}
	if len(t.Cardio) > MaxCardioPerTemplate {
		return issue("tooManyCardio", fmt.Sprintf("at most %d cardio blocks.", MaxCardioPerTemplate), "max", MaxCardioPerTemplate)
	}
	for j, c := range t.Cardio {
		if is := validateCardio(c, n); is != nil {
			return is.at(fmt.Sprintf("cardio block %d: ", j+1), "block", j+1)
		}
	}
	return nil
}

func validateExercise(e TemplateExerciseDocument, n int) *Issue {
	if (e.ExerciseID == nil) == (e.MobilityExerciseID == nil) {
		return issue("exerciseRef", "set exactly one of exerciseId and mobilityExerciseId.")
	}
	if !slices.Contains([]string{"primary", "secondary", "accessory"}, e.Role) {
		return issue("exerciseRole", "unknown role.")
	}
	if e.BaseSets < 1 || e.BaseSets > 20 {
		return issue("exerciseSets", "sets must be between 1 and 20.", "max", 20)
	}
	if !inRange(e.BaseRepsMin, 1, 200) || !inRange(e.BaseRepsMax, 1, 200) ||
		e.BaseRepsMin != nil && e.BaseRepsMax != nil && *e.BaseRepsMin > *e.BaseRepsMax {
		return issue("exerciseReps", "reps must be between 1 and 200 and min must not exceed max.", "max", 200)
	}
	if !inRange(e.DurationSeconds, 1, 7200) {
		return issue("exerciseDuration", "duration must be between 1 and 7200 seconds.", "max", 7200)
	}
	if !inRange(e.DistanceMeters, 1, 100000) {
		return issue("exerciseDistance", "distance must be between 1 and 100000 meters.", "max", 100000)
	}
	if !inRange(e.RestSeconds, 0, 1800) {
		return issue("exerciseRest", "rest must be between 0 and 1800 seconds.", "max", 1800)
	}
	if !inRange(e.FromWeek, 1, n) || !inRange(e.ToWeek, 1, n) {
		return issue("weekRange", fmt.Sprintf("the week range must lie within weeks 1 to %d.", n), "max", n)
	}
	if e.FromWeek != nil && e.ToWeek != nil && *e.FromWeek > *e.ToWeek {
		return issue("weekOrder", "fromWeek must not be greater than toWeek.")
	}
	return nil
}

func validateCardio(c CardioBlockDocument, n int) *Issue {
	if c.FromWeek < 1 || c.ToWeek > n || c.FromWeek > c.ToWeek {
		return issue("weekRange", fmt.Sprintf("the week range must satisfy 1 <= fromWeek <= toWeek <= %d.", n), "max", n)
	}
	if !slices.Contains(Enums.CardioModalities, c.Modality) {
		return issue("cardioModality", "unknown modality.")
	}
	if k := utf8.RuneCountInString(c.Description); k < 1 || k > 500 {
		return issue("cardioDescription", "the description must have 1 to 500 characters.", "max", 500)
	}
	for _, v := range []*int{c.TargetMinutes, c.WarmupMinutes, c.CooldownMinutes} {
		if !inRange(v, 0, 1000) {
			return issue("cardioMinutes", "minutes must be between 0 and 1000.", "max", 1000)
		}
	}
	if !inRange(c.Repeats, 1, 200) {
		return issue("cardioRepeats", "repeats must be between 1 and 200.", "max", 200)
	}
	if !inRange(c.WorkSeconds, 0, 7200) || !inRange(c.RecoverySeconds, 0, 7200) {
		return issue("cardioSeconds", "work and recovery seconds must be between 0 and 7200.", "max", 7200)
	}
	return nil
}
