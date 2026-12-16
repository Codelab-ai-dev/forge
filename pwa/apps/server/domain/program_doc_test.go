package domain

import (
	"strings"
	"testing"
)

func validDoc() *ProgramDocument {
	id := "11111111-1111-4111-8111-111111111111"
	one, five := 1, 5
	d := &ProgramDocument{
		Name:          "Mine",
		DurationWeeks: 4,
		Phases: []PhaseDocument{
			{PhaseNumber: 1, Name: "A", StartWeek: 1, EndWeek: 2},
			{PhaseNumber: 2, Name: "B", StartWeek: 3, EndWeek: 4},
		},
		Templates: []TemplateDocument{{
			Name: "Day", SessionType: "strength", Weekday: 1,
			Exercises: []TemplateExerciseDocument{{ExerciseID: &id, Role: "primary", BaseSets: 3, BaseRepsMin: &one, BaseRepsMax: &five}},
		}},
	}
	for w := 1; w <= 4; w++ {
		d.Weeks = append(d.Weeks, WeekRule{WeekNumber: w, PhaseNumber: (w + 1) / 2, MainSetsMin: 2, MainSetsMax: 3,
			MainRepsMin: 5, MainRepsMax: 8, RirMin: 1, RirMax: 3, AccessorySetsCap: 2})
	}
	d.Normalize()
	return d
}

func TestValidateProgramDocument(t *testing.T) {
	if is := ValidateProgramDocument(validDoc()); is != nil {
		t.Fatalf("valid document rejected: %s", is.Text)
	}
	id := "11111111-1111-4111-8111-111111111111"
	cases := []struct {
		name   string
		mutate func(d *ProgramDocument)
		want   string
	}{
		{"blank name", func(d *ProgramDocument) { d.Name = "  " }, "name"},
		{"duration", func(d *ProgramDocument) { d.DurationWeeks = 0 }, "duration"},
		{"week gap", func(d *ProgramDocument) { d.Weeks = append(d.Weeks[:1], d.Weeks[2:]...) }, "Week 2 is missing"},
		{"duplicate week", func(d *ProgramDocument) { d.Weeks[1].WeekNumber = 1 }, "more than once"},
		{"unknown phase", func(d *ProgramDocument) { d.Weeks[0].PhaseNumber = 9 }, "phase 9"},
		{"phase gap", func(d *ProgramDocument) { d.Phases[1].StartWeek = 4 }, "not covered"},
		{"phase overlap", func(d *ProgramDocument) { d.Phases[1].StartWeek = 2 }, "overlaps"},
		{"phase short", func(d *ProgramDocument) { d.Phases[1].EndWeek = 3 }, "not covered"},
		{"bad sets", func(d *ProgramDocument) { d.Weeks[0].MainSetsMax = 1 }, "main sets"},
		{"bad weekday", func(d *ProgramDocument) { d.Templates[0].Weekday = 8 }, "weekday"},
		{"no templates", func(d *ProgramDocument) { d.Templates = nil }, "1 to 20"},
		{"too many templates", func(d *ProgramDocument) {
			for len(d.Templates) < 21 {
				d.Templates = append(d.Templates, d.Templates[0])
			}
		}, "1 to 20"},
		{"strength without exercises", func(d *ProgramDocument) { d.Templates[0].Exercises = nil }, "at least one exercise"},
		{"both ids", func(d *ProgramDocument) { d.Templates[0].Exercises[0].MobilityExerciseID = &id }, "exactly one"},
		{"no id", func(d *ProgramDocument) { d.Templates[0].Exercises[0].ExerciseID = nil }, "exactly one"},
		{"fromWeek after toWeek", func(d *ProgramDocument) {
			a, b := 3, 2
			d.Templates[0].Exercises[0].FromWeek, d.Templates[0].Exercises[0].ToWeek = &a, &b
		}, "fromWeek"},
		{"toWeek outside", func(d *ProgramDocument) {
			b := 5
			d.Templates[0].Exercises[0].ToWeek = &b
		}, "weeks 1 to 4"},
		{"cardio on mobility", func(d *ProgramDocument) {
			d.Templates[0].SessionType = "mobility"
			d.Templates[0].Cardio = []CardioBlockDocument{{FromWeek: 1, ToWeek: 1, Modality: "walk", Description: "x"}}
		}, "cardio"},
		{"cardio range", func(d *ProgramDocument) {
			d.Templates[0].Cardio = []CardioBlockDocument{{FromWeek: 2, ToWeek: 9, Modality: "walk", Description: "x"}}
		}, "week range"},
		{"repeated template id", func(d *ProgramDocument) {
			d.Templates = append(d.Templates, d.Templates[0])
			d.Templates[0].ID, d.Templates[1].ID = &id, &id
		}, "repeated"},
	}
	for _, c := range cases {
		d := validDoc()
		c.mutate(d)
		d.Normalize()
		var msg string
		if is := ValidateProgramDocument(d); is != nil {
			msg = is.Text
		}
		if msg == "" || !strings.Contains(msg, c.want) {
			t.Errorf("%s: got %q, want it to contain %q", c.name, msg, c.want)
		}
	}
}

func TestNormalizeDocument(t *testing.T) {
	d := validDoc()
	blankText := "   "
	d.Description = &blankText
	d.Goals = []string{" a ", ""}
	d.Normalize()
	if d.Description != nil || len(d.Goals) != 1 || d.Goals[0] != "a" {
		t.Fatalf("not normalized: %+v %v", d.Description, d.Goals)
	}
}
