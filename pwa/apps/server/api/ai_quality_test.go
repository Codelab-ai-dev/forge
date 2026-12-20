package api

import (
	"strings"
	"testing"
)

func qualityLibrary() aiLibrary {
	e := func(key string, muscles, secondary []string) libEntry {
		return libEntry{Key: key, ID: key, Name: key, Muscles: muscles, Secondary: secondary}
	}
	return aiLibrary{Exercises: []libEntry{
		e("squat", []string{"quads", "glutes"}, nil), e("leg_press", []string{"quads", "glutes"}, nil),
		e("rdl", []string{"hamstrings", "glutes"}, nil), e("leg_curl", []string{"hamstrings"}, nil),
		e("bench", []string{"chest"}, []string{"shoulders"}), e("incline", []string{"chest"}, []string{"shoulders"}),
		e("row", []string{"lats", "upper_back"}, []string{"rear_delts"}), e("pulldown", []string{"lats"}, nil),
		e("press", []string{"shoulders"}, nil), e("lateral", []string{"shoulders"}, nil),
	}}
}

func goodProgram() aiProgram {
	day := func(weekday int, keys ...string) aiTemplate {
		t := aiTemplate{Name: "Day", SessionType: "strength", Weekday: weekday}
		for _, k := range keys {
			t.Exercises = append(t.Exercises, aiExercisePrescription{ExerciseKey: k, Role: "accessory", Sets: 3, RepsMin: 8, RepsMax: 12, RestSeconds: 60})
		}
		return t
	}
	phase := func(from, to, repsMin, repsMax, rir int) aiPhase {
		return aiPhase{Name: "P", StartWeek: from, EndWeek: to, MainSetsMin: 3, MainSetsMax: 4, MainRepsMin: repsMin, MainRepsMax: repsMax,
			RirMin: rir, RirMax: rir + 1, AccessorySetsCap: 4}
	}
	return aiProgram{Name: "P", DurationWeeks: 8, Phases: []aiPhase{phase(1, 4, 8, 10, 3), phase(5, 8, 5, 7, 2)}, DeloadWeeks: []int{4, 8},
		Templates: []aiTemplate{
			day(1, "squat", "leg_press", "rdl", "leg_curl"), day(2, "bench", "incline", "row", "pulldown", "press"),
			day(4, "squat", "leg_press", "rdl", "leg_curl"), day(5, "bench", "incline", "row", "pulldown", "lateral"),
		}}
}

func review(t *testing.T, p aiProgram, b aiBrief) []string {
	t.Helper()
	lib := qualityLibrary()
	doc, err := programDocument(p, lib, len(p.Templates), b.Goals)
	if err != nil {
		t.Fatal(err)
	}
	finishProgram(doc, lib)
	return programIssues(doc, lib, b, p.MatchWeekdays)
}

func TestProgramIssues(t *testing.T) {
	brief := aiBrief{GymDays: 4, Goals: []string{"strength"}}
	if is := review(t, goodProgram(), brief); len(is) != 0 {
		t.Fatalf("good program: %v", is)
	}
	cases := []struct {
		name, want, notes string
		mut               func(p *aiProgram)
	}{
		{"short", "durationWeeks is 4", "", func(p *aiProgram) { p.DurationWeeks, p.Phases, p.DeloadWeeks = 4, p.Phases[:1], []int{4} }},
		{"no deload", "no deload week", "", func(p *aiProgram) { p.DeloadWeeks = nil }},
		{"flat", "make the phases progress", "", func(p *aiProgram) {
			p.Phases[1] = p.Phases[0]
			p.Phases[1].StartWeek, p.Phases[1].EndWeek = 5, 8
		}},
		{"no hamstrings", "hamstrings get only", "", func(p *aiProgram) {
			p.Templates[0].Exercises, p.Templates[2].Exercises = p.Templates[0].Exercises[:2], p.Templates[2].Exercises[:2]
		}},
		{"once a week", "chest are trained on one day", "", func(p *aiProgram) { p.Templates[3].Exercises = p.Templates[3].Exercises[2:] }},
		{"push over pull", "pull at least as much", "", func(p *aiProgram) {
			p.Templates[1].Exercises[3].ExerciseKey = "lateral"
		}},
		{"consecutive legs", "are consecutive", "", func(p *aiProgram) { p.Templates[2].Weekday, p.Templates[1].Weekday = 2, 4 }},
		{"sunday and monday", "weekdays 7 and 1", "", func(p *aiProgram) { p.Templates[2].Weekday = 7 }},
		{"before the match", "before the match on weekday 5", "partido los viernes", func(p *aiProgram) { p.MatchWeekdays = []int{5} }},
		{"too long", "asked for at most 15", "máximo 15 minutos", func(p *aiProgram) {}},
		{"duplicate", "same exercise twice", "", func(p *aiProgram) { p.Templates[0].Exercises[1].ExerciseKey = "squat" }},
	}
	for _, c := range cases {
		p := goodProgram()
		c.mut(&p)
		b := brief
		b.Notes = c.notes
		if got := strings.Join(review(t, p, b), "\n"); !strings.Contains(got, c.want) {
			t.Errorf("%s: want %q in:\n%s", c.name, c.want, got)
		}
	}
	// What the athlete asks for is not an issue, and matches only come from the notes.
	p := goodProgram()
	p.DurationWeeks, p.Phases, p.DeloadWeeks, p.MatchWeekdays = 4, p.Phases[:1], []int{4}, []int{1}
	if is := review(t, p, aiBrief{GymDays: 4, Notes: "quiero 4 semanas"}); len(is) != 1 || !strings.Contains(is[0], "match") {
		t.Errorf("asked for 4 weeks: %v", is)
	}
	p = goodProgram()
	p.MatchWeekdays = []int{1}
	if is := review(t, p, brief); len(is) != 0 {
		t.Errorf("match day without notes: %v", is)
	}
}

func TestFinishProgram(t *testing.T) {
	lib, p := qualityLibrary(), goodProgram()
	p.Templates[0].EstimatedMinutes = 600
	p.Templates[1].IsLegDemanding = true
	p.Templates[0].Exercises[0].RepsMin, p.Templates[0].Exercises[0].RepsMax = 0, 0
	doc, err := programDocument(p, lib, 4, nil)
	if err != nil {
		t.Fatal(err)
	}
	finishProgram(doc, lib)
	legs, upper := doc.Templates[0], doc.Templates[1]
	// 4 exercises × 3 sets × (40 + 60) s.
	if *legs.EstimatedMinutes != 20 || !legs.IsLegDemanding || upper.IsLegDemanding {
		t.Errorf("%+v", legs)
	}
	if e := legs.Exercises[0]; *e.BaseRepsMin != 10 || *e.BaseRepsMax != 15 {
		t.Errorf("reps not filled: %+v", e)
	}
}

func TestDeloadWeeksAreLightenedOnce(t *testing.T) {
	p := goodProgram()
	// Deload week 4 left out of the phases; week 8 in a light phase of its own.
	p.Phases[0].EndWeek, p.Phases[1].EndWeek = 3, 7
	light := p.Phases[1]
	light.StartWeek, light.EndWeek, light.MainSetsMin, light.MainSetsMax, light.RirMin, light.RirMax = 8, 8, 2, 2, 5, 6
	p.Phases = append(p.Phases, light)
	doc, err := programDocument(p, qualityLibrary(), 4, nil)
	if err != nil {
		t.Fatal(err)
	}
	if w := doc.Weeks[3]; w.PhaseNumber != 1 || !w.IsDeload || w.MainSetsMin != 2 || w.RirMin != 5 {
		t.Errorf("week 4: %+v", w)
	}
	// From phase 2 (3-4 sets, RIR 2-3), not from the light phase.
	if w := doc.Weeks[7]; w.PhaseNumber != 3 || w.MainSetsMin != 2 || w.MainSetsMax != 3 || w.RirMin != 4 || w.RirMax != 5 {
		t.Errorf("week 8: %+v", w)
	}
}

func TestPlyometrics(t *testing.T) {
	lib := qualityLibrary()
	plyo := func(key, impact, region string) libEntry {
		return libEntry{Key: key, ID: key, Name: key, Category: plyometric, Region: region, Muscles: []string{"quads", "glutes"}, Impact: impact}
	}
	lib.Exercises = append(lib.Exercises, plyo("pogo", "low", "lower"), plyo("box", "low", "lower"), plyo("cmj", "moderate", "lower"), plyo("drop", "high", "lower"))
	jump := func(key string, sets, reps, from int) aiExercisePrescription {
		return aiExercisePrescription{ExerciseKey: key, Role: "primary", Sets: sets, RepsMin: reps, RepsMax: reps, RestSeconds: 90, FromWeek: from}
	}
	run := func(b aiBrief, matchDays []int, add map[int][]aiExercisePrescription) (string, aiProgram) {
		p := goodProgram()
		for i, xs := range add {
			p.Templates[i].Exercises = append(p.Templates[i].Exercises, xs...)
		}
		doc, err := programDocument(p, lib, 4, nil)
		if err != nil {
			t.Fatal(err)
		}
		finishProgram(doc, lib)
		for i := range add {
			if e := doc.Templates[i].Exercises[0]; !strings.Contains("pogo box cmj drop", *e.ExerciseID) || e.Role != "accessory" {
				t.Errorf("jumps must go first as accessories: %+v", e)
			}
		}
		return strings.Join(programIssues(doc, lib, b, matchDays), "\n"), p
	}
	returning := aiBrief{GymDays: 4, Experience: "returning", Notes: "quiero pliometría"}
	type xs = map[int][]aiExercisePrescription
	pogo, box, cmj, hard := jump("pogo", 3, 10, 0), jump("box", 3, 5, 0), jump("cmj", 3, 5, 7), jump("drop", 3, 4, 7)
	good := []aiExercisePrescription{pogo, box, cmj}
	cases := []struct {
		name, want string
		brief      aiBrief
		match      []int
		add        xs
	}{
		{"asked and missing", "asked for plyometrics and there are none", returning, nil, nil},
		{"good", "", returning, nil, xs{0: good}},
		{"high impact later", "", returning, nil, xs{0: {pogo, box, hard}}},
		{"too many contacts", "keep it within 80", returning, nil, xs{0: {jump("pogo", 3, 15, 0), jump("box", 3, 15, 0), cmj}}},
		{"token dose", "too few to train power", returning, nil, xs{0: {jump("box", 3, 5, 0)}}},
		{"one kind", "only 1 different", returning, nil, xs{0: {pogo}}},
		{"no progression", "never progress", returning, nil, xs{0: {pogo, box, jump("cmj", 3, 5, 0)}}},
		{"high impact too early", "start it in week 5", returning, nil, xs{0: {pogo, box, jump("drop", 3, 4, 2)}}},
		{"beginner", "too much for a beginner", aiBrief{GymDays: 4, Experience: "beginner"}, nil, xs{0: {pogo, box, hard}}},
		{"refused", "asked for no jumps", aiBrief{GymDays: 4, Notes: "sin saltos, me duele la rodilla"}, nil, xs{0: good}},
		{"consecutive", "jumps on consecutive weekdays 1 and 2", returning, nil, xs{0: good, 1: good}},
		{"before the match", "the jumps on weekday 2", returning, []int{3}, xs{1: good}},
	}
	for _, c := range cases {
		got, _ := run(c.brief, c.match, c.add)
		if c.want == "" && got != "" || !strings.Contains(got, c.want) {
			t.Errorf("%s: want %q, got:\n%s", c.name, c.want, got)
		}
	}
	p := goodProgram()
	p.Templates = append(p.Templates, aiTemplate{Name: "Jumps", SessionType: "conditioning", Weekday: 3,
		Exercises: []aiExercisePrescription{pogo, box, cmj}})
	doc, err := programDocument(p, lib, 4, nil)
	if err != nil {
		t.Fatal(err)
	}
	finishProgram(doc, lib)
	if got := strings.Join(programIssues(doc, lib, returning, nil), "\n"); !strings.Contains(got, "extra day for plyometrics") {
		t.Errorf("extra day: %s", got)
	}
	for notes, want := range map[string]bool{"agrega pliometria": true, "más potencia": true, "sin saltos": false, "no quiero pliometría": false, "45 minutos": false} {
		if got := (aiBrief{Notes: notes}).wantsPlyometrics(); got != want {
			t.Errorf("%q: %v", notes, got)
		}
	}
}
