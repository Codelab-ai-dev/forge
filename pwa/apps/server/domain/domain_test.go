package domain

import (
	"slices"
	"testing"
	"time"
)

// Mirrors packages/domain/test: the Go logic must give the same results.

func prep(t *testing.T) ProgramBlueprint {
	t.Helper()
	bp, ok := Blueprint("athletic_prep_16w")
	if !ok {
		t.Fatal("athletic_prep_16w missing")
	}
	return bp
}

func week(t *testing.T, n int) WeekRule {
	for _, w := range prep(t).Weeks {
		if w.WeekNumber == n {
			return w
		}
	}
	t.Fatalf("week %d missing", n)
	return WeekRule{}
}

func p(v int) *int { return &v }

var (
	squat  = PrescriptionTemplate{Role: "primary", BaseSets: 3, BaseRepsMin: p(6), BaseRepsMax: p(8), RestSeconds: p(150)}
	rdl    = PrescriptionTemplate{Role: "secondary", BaseSets: 3, BaseRepsMin: p(8), BaseRepsMax: p(8)}
	calves = PrescriptionTemplate{Role: "accessory", BaseSets: 3, BaseRepsMin: p(12), BaseRepsMax: p(15)}
)

func reps(r *ResolvedPrescription) [2]int { return [2]int{*r.RepsMin, *r.RepsMax} }

func TestResolvePrescription(t *testing.T) {
	r := ResolvePrescription(squat, week(t, 1))
	if r.Sets != 2 || r.OptionalExtraSets != 0 || reps(r) != [2]int{10, 12} || *r.RirMin != 4 || *r.RirMax != 5 ||
		*r.RestSeconds != 150 || !slices.Contains(r.Notes, "weekRuleApplied") {
		t.Errorf("week 1 primary: %+v", r)
	}
	for _, tmpl := range []PrescriptionTemplate{squat, rdl, calves} {
		if ResolvePrescription(tmpl, week(t, 1)).Sets >= tmpl.BaseSets {
			t.Errorf("week 1 prescribes the template maximum for %s", tmpl.Role)
		}
	}
	r = ResolvePrescription(squat, week(t, 7))
	if r.Sets != 3 || r.OptionalExtraSets != 1 || !slices.Contains(r.Notes, "extraSetsIfTolerated") || *r.RirMin != 2 {
		t.Errorf("week 7 primary: %+v", r)
	}
	if r := ResolvePrescription(squat, week(t, 9)); reps(r) != [2]int{4, 6} || r.Sets != 3 {
		t.Errorf("week 9 primary: %+v", r)
	}
	if r := ResolvePrescription(rdl, week(t, 10)); reps(r) != [2]int{8, 8} || r.Sets != 3 || r.OptionalExtraSets != 0 ||
		!slices.Contains(r.Notes, "templateRepsKept") {
		t.Errorf("week 10 secondary: %+v", r)
	}
	if r := ResolvePrescription(calves, week(t, 2)); r.Sets != 2 || reps(r) != [2]int{12, 15} ||
		!slices.Contains(r.Notes, "setsCappedByWeek") {
		t.Errorf("week 2 accessory: %+v", r)
	}
	if ResolvePrescription(calves, week(t, 5)).Sets != 3 {
		t.Error("week 5 accessory should have 3 sets")
	}
	w7, w8 := ResolvePrescription(squat, week(t, 7)), ResolvePrescription(squat, week(t, 8))
	if w8.Sets >= w7.Sets || *w8.RirMin <= *w7.RirMin || !slices.Contains(w8.Notes, "deloadWeek") {
		t.Errorf("deload: %+v", w8)
	}
	nordic := PrescriptionTemplate{Role: "accessory", BaseSets: 1, BaseRepsMin: p(3), BaseRepsMax: p(5), FromWeek: p(5), ToWeek: p(8)}
	if ResolvePrescription(nordic, week(t, 4)) != nil || ResolvePrescription(nordic, week(t, 5)) == nil ||
		ResolvePrescription(nordic, week(t, 9)) != nil {
		t.Error("week windows")
	}
}

var layout = []TemplateSlot{
	{TemplateID: "lowerA", Weekday: 1}, {TemplateID: "upperA", Weekday: 2}, {TemplateID: "mobility", Weekday: 3},
	{TemplateID: "lowerB", Weekday: 4}, {TemplateID: "upperB", Weekday: 5}, {TemplateID: "conditioning", Weekday: 6},
}

func TestGenerateSchedule(t *testing.T) {
	slots := GenerateSchedule("2026-11-02", 16, layout)
	if len(slots) != 96 || slots[0].Date != "2026-11-02" || slots[0].TemplateID != "lowerA" || slots[95].Date != "2027-02-20" {
		t.Fatalf("Monday start: %d slots, first %+v, last %+v", len(slots), slots[0], slots[len(slots)-1])
	}
	for _, s := range slots {
		i := slices.IndexFunc(layout, func(l TemplateSlot) bool { return l.TemplateID == s.TemplateID })
		if IsoWeekday(s.Date) != layout[i].Weekday {
			t.Errorf("%s on weekday %d", s.TemplateID, IsoWeekday(s.Date))
		}
	}

	start := "2026-10-22" // Thursday
	slots = GenerateSchedule(start, 16, layout)
	var week1 []ScheduledSlot
	for _, s := range slots {
		if s.Date < start {
			t.Errorf("slot before start: %+v", s)
		}
		if s.WeekNumber == 1 {
			week1 = append(week1, s)
		}
	}
	if len(week1) != 6 || week1[0].TemplateID != "lowerB" || week1[0].Date != start || week1[5].Date > AddDays(start, 6) {
		t.Errorf("mid-week start week 1: %+v", week1)
	}
	if !slices.ContainsFunc(GenerateSchedule("2026-10-26", 2, layout), func(s ScheduledSlot) bool { return s.Date == "2026-11-02" }) {
		t.Error("month boundary")
	}
	if AddDays("2026-12-31", 1) != "2027-01-01" {
		t.Error("year boundary")
	}
}

func TestDates(t *testing.T) {
	for _, bad := range []string{"2026-02-30", "2026-2-03", "20260203", "2026-13-01", ""} {
		if IsDate(bad) {
			t.Errorf("%q accepted", bad)
		}
	}
	if !IsDate("2028-02-29") {
		t.Error("leap day refused")
	}
}

func TestClock(t *testing.T) {
	start := time.Date(2026, 12, 15, 10, 0, 0, 0, time.UTC)
	now := start.Add(20*time.Minute + 999*time.Millisecond)
	if got := ElapsedSeconds(start, now, nil, 120); got != 1080 {
		t.Errorf("elapsed = %d", got)
	}
	paused := start.Add(5 * time.Minute)
	if got := ElapsedSeconds(start, now, &paused, 0); got != 300 {
		t.Errorf("elapsed while paused = %d", got)
	}
	ends := start.Add(90*time.Second + 1*time.Millisecond)
	if got := RestRemainingSeconds(start, &ends); *got != 91 {
		t.Errorf("rest rounds up: %d", *got)
	}
	if got := RestRemainingSeconds(ends.Add(time.Second), &ends); *got != 0 {
		t.Errorf("finished rest: %d", *got)
	}
	if RestRemainingSeconds(start, nil) != nil {
		t.Error("no rest should be nil")
	}
}

func TestSeeds(t *testing.T) {
	bp := prep(t)
	if len(bp.Weeks) != 16 || len(bp.Phases) != 4 || len(bp.Templates) != 6 {
		t.Fatalf("blueprint: %d weeks, %d phases, %d templates", len(bp.Weeks), len(bp.Phases), len(bp.Templates))
	}
	keys := map[string]bool{}
	for _, e := range ExerciseSeeds {
		keys[e.Key] = true
	}
	for _, m := range MobilitySeeds {
		keys[m.Key] = true
	}
	for _, tmpl := range bp.Templates {
		for _, e := range tmpl.Exercises {
			k := e.ExerciseKey
			if k == nil {
				k = e.MobilityKey
			}
			if k == nil || !keys[*k] {
				t.Errorf("template %s references a missing seed", tmpl.Key)
			}
		}
	}
	if Enums.DefaultRestSeconds != 90 || len(Enums.SoccerSessionKinds) == 0 {
		t.Errorf("enums: %+v", Enums)
	}
}

func TestPlanSessionEstimates(t *testing.T) {
	w := week(t, 1)
	plan := PlanSession("Lower", nil, nil, "strength", 1, &w, []TemplateExerciseInput{
		{TemplateExerciseID: "a", ExerciseID: "x", Name: "Squat", Template: squat},
	}, nil)
	// 2 sets: 2×40 s work + 1×150 s rest = 230 s → 4 min.
	if plan.EstimatedMinutes == nil || *plan.EstimatedMinutes != 4 || plan.Cardio == nil {
		t.Errorf("strength estimate: %+v", plan)
	}
	mob := PlanSession("Mob", nil, nil, "mobility", 1, &w, []TemplateExerciseInput{{
		TemplateExerciseID: "b", ExerciseID: "y", Name: "Hip", IsMobility: true,
		Template: PrescriptionTemplate{Role: "accessory", BaseSets: 2, DurationSeconds: p(30), PerSide: true},
	}}, nil)
	// 2 sets × 2 sides × 30 s + 15 s = 135 s → 3 min; mobility is never periodized.
	if *mob.EstimatedMinutes != 3 || mob.Exercises[0].Prescription.RirMin != nil {
		t.Errorf("mobility estimate: %+v", mob)
	}
}
