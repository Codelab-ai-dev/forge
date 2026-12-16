package domain

import (
	"encoding/json"
	"math"
	"regexp"
	"slices"
	"time"
)

// ── LocalDate (yyyy-MM-dd) ──────────────────────────────────────────────────

var datePattern = regexp.MustCompile(`^\d{4}-\d{2}-\d{2}$`)

// ParseDate parses a strict yyyy-MM-dd calendar date (UTC midnight).
func ParseDate(s string) (time.Time, bool) {
	if !datePattern.MatchString(s) {
		return time.Time{}, false
	}
	t, err := time.Parse(time.DateOnly, s)
	return t, err == nil
}

func IsDate(s string) bool { _, ok := ParseDate(s); return ok }

func FormatDate(t time.Time) string { return t.UTC().Format(time.DateOnly) }

// AddDays adds n days to a valid date; it panics on an invalid one.
func AddDays(date string, n int) string {
	t, ok := ParseDate(date)
	if !ok {
		panic("invalid LocalDate " + date)
	}
	return FormatDate(t.AddDate(0, 0, n))
}

// IsoWeekday is 1 for Monday … 7 for Sunday.
func IsoWeekday(date string) int {
	t, _ := ParseDate(date)
	wd := int(t.Weekday())
	if wd == 0 {
		return 7
	}
	return wd
}

// ── Periodization ───────────────────────────────────────────────────────────

type ResolvedPrescription struct {
	Sets              int      `json:"sets"`
	OptionalExtraSets int      `json:"optionalExtraSets"`
	RepsMin           *int     `json:"repsMin"`
	RepsMax           *int     `json:"repsMax"`
	RirMin            *int     `json:"rirMin"`
	RirMax            *int     `json:"rirMax"`
	RestSeconds       *int     `json:"restSeconds"`
	DurationSeconds   *int     `json:"durationSeconds"`
	DistanceMeters    *int     `json:"distanceMeters"`
	PerSide           bool     `json:"perSide"`
	Notes             []string `json:"notes"`
}

func IsActiveInWeek(t PrescriptionTemplate, week int) bool {
	return (t.FromWeek == nil || week >= *t.FromWeek) && (t.ToWeek == nil || week <= *t.ToWeek)
}

func ptr[T any](v T) *T { return &v }

// ResolvePrescription adapts template targets to a program week; see
// periodization.ts for the rules. Returns nil when inactive that week.
func ResolvePrescription(t PrescriptionTemplate, w WeekRule) *ResolvedPrescription {
	if !IsActiveInWeek(t, w.WeekNumber) {
		return nil
	}
	notes := []string{}
	if w.IsDeload {
		notes = append(notes, "deloadWeek")
	}
	var sets, extra int
	repsMin, repsMax := t.BaseRepsMin, t.BaseRepsMax
	switch t.Role {
	case "primary":
		sets = w.MainSetsMin
		extra = w.MainSetsMax - w.MainSetsMin
		repsMin, repsMax = ptr(w.MainRepsMin), ptr(w.MainRepsMax)
		notes = append(notes, "weekRuleApplied")
	case "secondary":
		sets = min(w.MainSetsMin, t.BaseSets)
		extra = min(w.MainSetsMax, t.BaseSets) - sets
		if sets < t.BaseSets {
			notes = append(notes, "setsCappedByWeek")
		}
		notes = append(notes, "templateRepsKept")
	case "accessory":
		sets = min(t.BaseSets, w.AccessorySetsCap)
		if sets < t.BaseSets {
			notes = append(notes, "setsCappedByWeek")
		}
		notes = append(notes, "templateRepsKept")
	}
	if extra > 0 {
		notes = append(notes, "extraSetsIfTolerated")
	}
	return &ResolvedPrescription{
		Sets: sets, OptionalExtraSets: max(0, extra),
		RepsMin: repsMin, RepsMax: repsMax,
		RirMin: ptr(w.RirMin), RirMax: ptr(w.RirMax),
		RestSeconds: t.RestSeconds, DurationSeconds: t.DurationSeconds, DistanceMeters: t.DistanceMeters,
		PerSide: t.PerSide, Notes: notes,
	}
}

// Unperiodized uses the template as is (mobility, programs without week rules).
func Unperiodized(t PrescriptionTemplate) *ResolvedPrescription {
	return &ResolvedPrescription{
		Sets: t.BaseSets, RepsMin: t.BaseRepsMin, RepsMax: t.BaseRepsMax,
		RestSeconds: t.RestSeconds, DurationSeconds: t.DurationSeconds, DistanceMeters: t.DistanceMeters,
		PerSide: t.PerSide, Notes: []string{},
	}
}

// ── Session plan ────────────────────────────────────────────────────────────

const (
	workSecondsPerSet     = 40
	defaultRestSeconds    = 60
	secondsPerMobilityRep = 4
)

type PlannedExercise struct {
	TemplateExerciseID string                `json:"templateExerciseId"`
	ExerciseID         string                `json:"exerciseId"`
	Name               string                `json:"name"`
	IsMobility         bool                  `json:"isMobility"`
	Role               string                `json:"role"`
	Prescription       *ResolvedPrescription `json:"prescription"`
	LoadType           *string               `json:"loadType"`
	Notes              *string               `json:"notes"`
}

type PlannedCardio struct {
	FromWeek        int    `json:"-"`
	ToWeek          int    `json:"-"`
	Modality        string `json:"modality"`
	Description     string `json:"description"`
	TargetMinutes   *int   `json:"targetMinutes"`
	WarmupMinutes   *int   `json:"warmupMinutes"`
	CooldownMinutes *int   `json:"cooldownMinutes"`
	Repeats         *int   `json:"repeats"`
	WorkSeconds     *int   `json:"workSeconds"`
	RecoverySeconds *int   `json:"recoverySeconds"`
}

// UnmarshalJSON reads the blueprint form, which also carries the week range.
func (c *PlannedCardio) UnmarshalJSON(b []byte) error {
	type alias PlannedCardio
	var raw struct {
		alias
		FromWeek int `json:"fromWeek"`
		ToWeek   int `json:"toWeek"`
	}
	if err := json.Unmarshal(b, &raw); err != nil {
		return err
	}
	*c = PlannedCardio(raw.alias)
	c.FromWeek, c.ToWeek = raw.FromWeek, raw.ToWeek
	return nil
}

type SessionPlan struct {
	Name             string            `json:"name"`
	Focus            *string           `json:"focus"`
	Type             string            `json:"type"`
	WeekNumber       int               `json:"weekNumber"`
	Week             *WeekRule         `json:"week"`
	Exercises        []PlannedExercise `json:"exercises"`
	Cardio           []PlannedCardio   `json:"cardio"`
	EstimatedMinutes *int              `json:"estimatedMinutes"`
	Notes            *string           `json:"notes"`
}

type TemplateExerciseInput struct {
	TemplateExerciseID string
	ExerciseID         string
	Name               string
	IsMobility         bool
	Template           PrescriptionTemplate
	LoadType           *string
	Notes              *string
}

func ceilDiv60(seconds int) int { return int(math.Ceil(float64(seconds) / 60)) }

func strengthMinutes(items []*ResolvedPrescription, cardioMinutes int) int {
	seconds := 0
	for _, p := range items {
		rest := defaultRestSeconds
		if p.RestSeconds != nil {
			rest = *p.RestSeconds
		}
		seconds += p.Sets*workSecondsPerSet + (p.Sets-1)*rest
	}
	return ceilDiv60(seconds) + cardioMinutes
}

func mobilityMinutes(items []PrescriptionTemplate) int {
	seconds := 0
	for _, p := range items {
		sides := 1
		if p.PerSide {
			sides = 2
		}
		var perSet int
		switch {
		case p.DurationSeconds != nil:
			perSet = *p.DurationSeconds
		case p.BaseRepsMax != nil:
			perSet = *p.BaseRepsMax * secondsPerMobilityRep
		case p.BaseRepsMin != nil:
			perSet = *p.BaseRepsMin * secondsPerMobilityRep
		default:
			perSet = 10 * secondsPerMobilityRep
		}
		seconds += p.BaseSets*sides*perSet + 15
	}
	return ceilDiv60(seconds)
}

func PlanSession(name string, focus, notes *string, typ string, weekNumber int, week *WeekRule,
	exercises []TemplateExerciseInput, cardio []PlannedCardio) SessionPlan {
	planned := []PlannedExercise{}
	var active []PrescriptionTemplate
	for _, e := range exercises {
		if !IsActiveInWeek(e.Template, weekNumber) {
			continue
		}
		active = append(active, e.Template)
		var r *ResolvedPrescription
		if e.IsMobility || week == nil {
			r = Unperiodized(e.Template)
		} else {
			r = ResolvePrescription(e.Template, *week)
		}
		if r == nil {
			continue
		}
		planned = append(planned, PlannedExercise{
			TemplateExerciseID: e.TemplateExerciseID, ExerciseID: e.ExerciseID, Name: e.Name,
			IsMobility: e.IsMobility, Role: e.Template.Role, Prescription: r, LoadType: e.LoadType, Notes: e.Notes,
		})
	}
	if cardio == nil {
		cardio = []PlannedCardio{}
	}
	known, cardioMinutes := true, 0
	for _, c := range cardio {
		if c.TargetMinutes == nil {
			known = false
		} else {
			cardioMinutes += *c.TargetMinutes
		}
	}
	var minutes *int
	switch typ {
	case "strength":
		if len(planned) > 0 {
			items := make([]*ResolvedPrescription, len(planned))
			for i, p := range planned {
				items[i] = p.Prescription
			}
			minutes = ptr(strengthMinutes(items, cardioMinutes))
		}
	case "mobility":
		minutes = ptr(mobilityMinutes(active))
	case "conditioning", "soccer":
		if len(cardio) > 0 && known {
			minutes = ptr(cardioMinutes)
		}
	}
	return SessionPlan{Name: name, Focus: focus, Notes: notes, Type: typ, WeekNumber: weekNumber, Week: week,
		Exercises: planned, Cardio: cardio, EstimatedMinutes: minutes}
}

// ── Calendar ────────────────────────────────────────────────────────────────

type TemplateSlot struct {
	TemplateID string
	Weekday    int
	FromWeek   *int
	ToWeek     *int
}

type ScheduledSlot struct {
	TemplateID string
	WeekNumber int
	Date       string
}

// GenerateSchedule lays the templates over consecutive 7-day blocks that
// start on [start]; templates keep their order within a day.
func GenerateSchedule(start string, durationWeeks int, templates []TemplateSlot) []ScheduledSlot {
	var out []ScheduledSlot
	for week := 1; week <= durationWeeks; week++ {
		blockStart := AddDays(start, 7*(week-1))
		blockWeekday := IsoWeekday(blockStart)
		for _, t := range templates {
			if t.FromWeek != nil && week < *t.FromWeek || t.ToWeek != nil && week > *t.ToWeek {
				continue
			}
			offset := ((t.Weekday-blockWeekday)%7 + 7) % 7
			out = append(out, ScheduledSlot{TemplateID: t.TemplateID, WeekNumber: week, Date: AddDays(blockStart, offset)})
		}
	}
	slices.SortStableFunc(out, func(a, b ScheduledSlot) int { return compareStrings(a.Date, b.Date) })
	return out
}

func compareStrings(a, b string) int {
	switch {
	case a < b:
		return -1
	case a > b:
		return 1
	}
	return 0
}

// ── Session clock ───────────────────────────────────────────────────────────

// ElapsedSeconds is activity time since startedAt, excluding pauses.
func ElapsedSeconds(startedAt, now time.Time, pausedAt *time.Time, pausedTotal int) int {
	end := now
	if pausedAt != nil {
		end = *pausedAt
	}
	s := int(math.Floor(float64(end.Sub(startedAt).Milliseconds())/1000)) - pausedTotal
	return max(0, s)
}

// RestRemainingSeconds rounds up; nil when no rest is running.
func RestRemainingSeconds(now time.Time, endsAt *time.Time) *int {
	if endsAt == nil {
		return nil
	}
	left := endsAt.Sub(now).Milliseconds()
	if left <= 0 {
		return ptr(0)
	}
	return ptr(int(math.Ceil(float64(left) / 1000)))
}
