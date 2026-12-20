package api

// Training-quality review of an AI-built program. Structural validity is checked
// by programDocument; this looks at what a coach would object to. Problems are
// sent back to the model once; they never make a generation fail.

import (
	"fmt"
	"regexp"
	"slices"
	"strconv"
	"strings"

	"forge/server/domain"
)

// aiBrief is what the athlete asked for, as far as the review needs it.
type aiBrief struct {
	GymDays int
	Goals   []string
	Notes   string
	// Experience is the athlete's level (beginner, returning, ...).
	Experience string
}

var (
	minutesRe  = regexp.MustCompile(`(?i)\b(\d{2,3})\s*(?:min\b|mins\b|minutos?\b|minutes?\b)`)
	durationRe = regexp.MustCompile(`(?i)\b(semanas?|weeks?|mes|meses|months?)\b`)
)

var (
	plyoRe   = regexp.MustCompile(`(?i)pliom|plyom|\bsalt(o|os|ar)\b|\bjump(s|ing)?\b|explosiv|\bpotencia\b|\bpower\b`)
	noPlyoRe = regexp.MustCompile(`(?i)\b(sin|no|nada de|evitar?|without|avoid|not?)\b[^.,;]{0,25}(pliom|plyom|salt(o|os|ar)\b|jump)`)
)

// wantsPlyometrics and refusesPlyometrics read the athlete's notes.
func (b aiBrief) refusesPlyometrics() bool { return noPlyoRe.MatchString(b.Notes) }
func (b aiBrief) wantsPlyometrics() bool {
	return plyoRe.MatchString(b.Notes) && !b.refusesPlyometrics()
}

// novice athletes start with low contact counts and impact.
func (b aiBrief) novice() bool { return b.Experience == "beginner" || b.Experience == "returning" }

// maxContacts bounds the lower-body plyometric contacts of a session, at the low
// end of the usual guidelines (80-100 for beginners, 100-120 for intermediates).
func (b aiBrief) maxContacts() int {
	if b.novice() {
		return 80
	}
	return 100
}

// minContacts is the least jump work per session worth programming, in its fullest week.
const minContacts = 30

const plyometric = "plyometric"

// maxMinutes is the session length limit written in the notes, 0 when there is none.
func (b aiBrief) maxMinutes() int {
	m := minutesRe.FindStringSubmatch(b.Notes)
	if m == nil {
		return 0
	}
	n, _ := strconv.Atoi(m[1])
	return n
}

// muscleGroups are the groups every balanced program trains, by library muscle keys.
var muscleGroups = []struct {
	Name    string
	Muscles []string
}{
	{"quads", []string{"quads"}},
	{"hamstrings", []string{"hamstrings"}},
	{"glutes", []string{"glutes"}},
	{"chest", []string{"chest"}},
	{"back", []string{"lats", "upper_back"}},
	{"shoulders", []string{"shoulders", "rear_delts"}},
}

func containsAny(have, want []string) bool {
	return slices.ContainsFunc(have, func(m string) bool { return slices.Contains(want, m) })
}

// groupCredit counts a set fully for a primary muscle and half for a secondary one.
// Plyometrics train power, not muscle volume.
func groupCredit(e libEntry, muscles []string) float64 {
	switch {
	case e.Category == plyometric:
		return 0
	case containsAny(e.Muscles, muscles):
		return 1
	case containsAny(e.Secondary, muscles):
		return 0.5
	}
	return 0
}

// minWeeklySets is the least weekly volume per muscle group for the days available.
func (b aiBrief) minWeeklySets() float64 {
	n := 8.0
	switch {
	case b.GymDays <= 1:
		n = 3
	case b.GymDays == 2:
		n = 5
	case b.GymDays == 3:
		n = 6
	case slices.Contains(b.Goals, "hypertrophy"):
		n = 10
	}
	if m := b.maxMinutes(); m > 0 && m <= 50 {
		n *= 0.6
	}
	return n
}

// maxWeeklySets is generous: pressing and rows add half sets to the shoulders.
const maxWeeklySets = 25

// resolvedSets is what the athlete will see for an exercise in a week.
func resolvedSets(e domain.TemplateExerciseDocument, w domain.WeekRule) int {
	if !domain.IsActiveInWeek(domain.PrescriptionTemplate{FromWeek: e.FromWeek, ToWeek: e.ToWeek}, w.WeekNumber) {
		return 0
	}
	if e.MobilityExerciseID != nil {
		return e.BaseSets
	}
	r := domain.ResolvePrescription(domain.PrescriptionTemplate{Role: e.Role, BaseSets: e.BaseSets, FromWeek: e.FromWeek, ToWeek: e.ToWeek}, w)
	if r == nil {
		return 0
	}
	return r.Sets
}

// sessionMinutes estimates a strength session: 40 s per set (twice per side) plus
// the rest after every set, which also covers changing exercise, plus its cardio.
func sessionMinutes(t domain.TemplateDocument, w domain.WeekRule) int {
	seconds := 0
	for _, e := range t.Exercises {
		work, rest := 40, 60
		if e.DurationSeconds != nil {
			work = *e.DurationSeconds
		}
		if e.PerSide {
			work *= 2
		}
		if e.RestSeconds != nil {
			rest = *e.RestSeconds
		}
		seconds += resolvedSets(e, w) * (work + rest)
	}
	for _, c := range t.Cardio {
		if c.TargetMinutes != nil && w.WeekNumber >= c.FromWeek && w.WeekNumber <= c.ToWeek {
			seconds += *c.TargetMinutes * 60
		}
	}
	return (seconds + 59) / 60
}

// legSets counts the hard lower-body sets of a session; low-impact jumps are not hard.
func legSets(t domain.TemplateDocument, lib map[string]libEntry, w domain.WeekRule) int {
	n := 0
	for _, e := range t.Exercises {
		if e.ExerciseID != nil && lib[*e.ExerciseID].Impact != "low" && containsAny(lib[*e.ExerciseID].Muscles, []string{"quads", "hamstrings", "glutes"}) {
			n += resolvedSets(e, w)
		}
	}
	return n
}

// heavyLegSets is the leg volume from which a session needs a day of recovery.
const heavyLegSets = 5

func firstTrainingWeek(doc *domain.ProgramDocument) domain.WeekRule {
	for _, w := range doc.Weeks {
		if !w.IsDeload {
			return w
		}
	}
	return doc.Weeks[0]
}

// finishProgram replaces what the model only guesses (session length, whether a
// session is hard on the legs) with values computed from the sets, and gives a
// rep range to exercises left without one.
func finishProgram(doc *domain.ProgramDocument, lib aiLibrary) {
	byID, week := lib.byID(), firstTrainingWeek(doc)
	for i := range doc.Templates {
		t := &doc.Templates[i]
		if t.SessionType != "strength" {
			continue
		}
		// Jumps and throws go first, when the athlete is fresh, and keep their own sets and reps.
		plyo := func(e domain.TemplateExerciseDocument) int {
			if e.ExerciseID != nil && byID[*e.ExerciseID].Category == plyometric {
				return 0
			}
			return 1
		}
		warmup := slices.IndexFunc(t.Exercises, func(e domain.TemplateExerciseDocument) bool { return e.MobilityExerciseID == nil })
		if warmup >= 0 {
			slices.SortStableFunc(t.Exercises[warmup:], func(a, b domain.TemplateExerciseDocument) int { return plyo(a) - plyo(b) })
		}
		for j := range t.Exercises {
			e := &t.Exercises[j]
			if plyo(*e) == 0 {
				e.Role = "accessory"
				if e.BaseRepsMin == nil && e.BaseRepsMax == nil && e.DurationSeconds == nil {
					lo, hi := 4, 6
					e.BaseRepsMin, e.BaseRepsMax = &lo, &hi
				}
			}
			if e.BaseRepsMin != nil || e.BaseRepsMax != nil || e.DurationSeconds != nil {
				continue
			}
			lo, hi := 10, 15
			if e.Role != "accessory" {
				lo, hi = week.MainRepsMin, week.MainRepsMax
			}
			e.BaseRepsMin, e.BaseRepsMax = &lo, &hi
		}
		t.IsLegDemanding = legSets(*t, byID, week) >= heavyLegSets
		t.EstimatedMinutes = optInt(min(600, sessionMinutes(*t, week)))
	}
}

func dayBefore(weekday int) int { return (weekday+5)%7 + 1 }

// programIssues lists what a coach would correct, as instructions for the model.
// Call finishProgram first.
func programIssues(doc *domain.ProgramDocument, lib aiLibrary, brief aiBrief, matchDays []int) []string {
	var out []string
	add := func(format string, args ...any) { out = append(out, fmt.Sprintf(format, args...)) }
	byID, week := lib.byID(), firstTrainingWeek(doc)

	if doc.DurationWeeks < 8 && !durationRe.MatchString(brief.Notes) {
		add("durationWeeks is %d; the athlete did not ask for a short program, use 8 to 12", doc.DurationWeeks)
	}
	deloads := 0
	rules := map[string]bool{}
	for _, w := range doc.Weeks {
		if w.IsDeload {
			deloads++
			continue
		}
		rules[fmt.Sprint(w.MainSetsMin, w.MainRepsMin, w.MainRepsMax, w.RirMin, w.RirMax)] = true
	}
	if doc.DurationWeeks >= 6 && deloads == 0 {
		add("there is no deload week; add one about every 4th to 6th week in deloadWeeks")
	}
	if doc.DurationWeeks >= 6 && len(rules) < 2 {
		add("every week has the same main sets, reps and RIR; make the phases progress (more sets, or fewer reps at a lower RIR)")
	}

	// Weekly volume and frequency per muscle group, as the athlete will see it.
	sets, days := map[string]float64{}, map[string]int{}
	var legDays []int
	for _, t := range doc.Templates {
		if t.SessionType != "strength" {
			continue
		}
		if t.IsLegDemanding {
			legDays = append(legDays, t.Weekday)
		}
		seen := map[string]bool{}
		for _, e := range t.Exercises {
			if e.ExerciseID == nil {
				continue
			}
			if seen[*e.ExerciseID] && e.FromWeek == nil && e.ToWeek == nil {
				add("%q has the same exercise twice", t.Name)
			}
			seen[*e.ExerciseID] = true
		}
		for _, g := range muscleGroups {
			total := 0.0
			for _, e := range t.Exercises {
				if e.ExerciseID != nil {
					total += groupCredit(byID[*e.ExerciseID], g.Muscles) * float64(resolvedSets(e, week))
				}
			}
			sets[g.Name] += total
			if total >= 2 {
				days[g.Name]++
			}
		}
		if limit := brief.maxMinutes(); limit > 0 && t.EstimatedMinutes != nil && *t.EstimatedMinutes > limit+5 {
			add("%q takes about %d minutes; the athlete asked for at most %d", t.Name, *t.EstimatedMinutes, limit)
		}
	}
	least := brief.minWeeklySets()
	for _, g := range muscleGroups {
		switch n := sets[g.Name]; {
		case n < least*0.9:
			add("%s get only %.1f effective sets per week in week %d; aim for at least %.0f (unless an injury prevents it)", g.Name, n, week.WeekNumber, least)
		case n > maxWeeklySets:
			add("%s get %.1f effective sets per week; keep it under %d", g.Name, n, maxWeeklySets)
		}
		if brief.GymDays >= 3 && days[g.Name] == 1 {
			add("%s are trained on one day only; spread them over at least 2 days", g.Name)
		}
	}
	if sets["back"] < sets["chest"] {
		add("back has less volume (%.1f sets) than chest (%.1f); pull at least as much as you push", sets["back"], sets["chest"])
	}

	out = append(out, plyometricIssues(doc, byID, brief, matchDays)...)

	// Recovery between leg sessions and before matches.
	for _, d := range legDays {
		if slices.Contains(legDays, dayBefore(d)) {
			add("leg-heavy sessions on weekdays %d and %d are consecutive; leave a day between them", dayBefore(d), d)
		}
	}
	for _, m := range matchDays {
		// Match days can only come from the notes.
		if m < 1 || m > 7 || strings.TrimSpace(brief.Notes) == "" {
			continue
		}
		for _, d := range legDays {
			if d == m || d == dayBefore(m) {
				add("the leg-heavy session on weekday %d is on or right before the match on weekday %d; move it or make that session upper body", d, m)
			}
		}
	}
	return out
}

// plyometricIssues checks that jumps are there when asked for, and their dose and progression.
func plyometricIssues(doc *domain.ProgramDocument, byID map[string]libEntry, brief aiBrief, matchDays []int) []string {
	var out []string
	add := func(format string, args ...any) { out = append(out, fmt.Sprintf(format, args...)) }
	found, progresses := false, false
	kinds := map[string]bool{}
	var jumpDays []int
	for _, t := range doc.Templates {
		contacts := map[int]int{}
		jumps, extraDay := false, false
		for _, e := range t.Exercises {
			if e.ExerciseID == nil || byID[*e.ExerciseID].Category != plyometric {
				continue
			}
			found = true
			x := byID[*e.ExerciseID]
			kinds[x.ID] = true
			extraDay = t.SessionType != "strength"
			progresses = progresses || e.FromWeek != nil && *e.FromWeek > 1
			if x.Impact == "high" {
				switch {
				case brief.Experience == "beginner":
					add("%s (%q) has high impact, too much for a beginner; use a low or moderate one", x.Key, t.Name)
				case brief.Experience == "returning" && (e.FromWeek == nil || *e.FromWeek < 5):
					add("%s (%q) has high impact; for a returning athlete start it in week 5 or later (fromWeek) after an easier one", x.Key, t.Name)
				}
			}
			if x.Region != "lower" {
				continue
			}
			jumps = true
			reps := 0
			if e.BaseRepsMax != nil {
				reps = *e.BaseRepsMax
			}
			if e.PerSide {
				reps *= 2
			}
			for _, w := range doc.Weeks {
				contacts[w.WeekNumber] += resolvedSets(e, w) * reps
			}
		}
		most := 0
		for _, n := range contacts {
			most = max(most, n)
		}
		if most > brief.maxContacts() {
			add("%q has up to %d jump contacts; keep it within %d", t.Name, most, brief.maxContacts())
		}
		if extraDay {
			add("%q is an extra day for plyometrics; move them to the start of the strength sessions", t.Name)
		}
		if jumps {
			jumpDays = append(jumpDays, t.Weekday)
			if most < minContacts {
				add("%q has only %d jump contacts, too few to train power; use 2 or 3 different jumps and reach %d to %d", t.Name, most, minContacts, brief.maxContacts())
			}
		}
	}
	switch {
	case brief.refusesPlyometrics() && found:
		add("the athlete asked for no jumps; remove the plyometric exercises")
	case brief.wantsPlyometrics() && !found:
		add("the athlete asked for plyometrics and there are none; add 2 or 3 exercises of category plyometric to 1 or 2 sessions")
	}
	if found && !brief.refusesPlyometrics() {
		if len(kinds) < 3 {
			add("only %d different plyometric exercises; use at least 3 (vertical, horizontal or lateral, and a quick ankle one)", len(kinds))
		}
		if doc.DurationWeeks >= 8 && !progresses {
			add("the plyometrics never progress; end the easier jumps with toWeek and start harder ones with fromWeek in the next phase")
		}
		if len(jumpDays) > 2 {
			add("there are jumps on %d days; keep them to 2", len(jumpDays))
		}
	}
	for _, d := range jumpDays {
		if slices.Contains(jumpDays, dayBefore(d)) {
			add("there are jumps on consecutive weekdays %d and %d; leave a day between them", dayBefore(d), d)
		}
		for _, m := range matchDays {
			if m >= 1 && m <= 7 && strings.TrimSpace(brief.Notes) != "" && (d == m || d == dayBefore(m)) {
				add("the jumps on weekday %d are on or right before the match on weekday %d; move them", d, m)
			}
		}
	}
	return out
}

func issuesError(issues []string) error {
	return fmt.Errorf("the program is valid but a coach would correct this:\n- %s", strings.Join(issues, "\n- "))
}
