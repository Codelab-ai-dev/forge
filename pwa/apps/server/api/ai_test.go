package api

import (
	"context"
	"encoding/json"
	"net/http"
	"net/http/httptest"
	"strings"
	"sync/atomic"
	"testing"

	"forge/server/domain"
)

func TestParseReport(t *testing.T) {
	long := strings.Repeat("x", 900)
	r, err := parseReport("```json\n" + `{"headline":" Good ","summary":"S","highlights":["a"," ","b","c","d","e","f"],"concerns":[],"recommendations":["` + long + `"]}` + "\n```")
	if err != nil {
		t.Fatal(err)
	}
	if r.Headline != "Good" || len(r.Highlights) != 5 || r.Highlights[1] != "b" || len(r.Concerns) != 0 {
		t.Errorf("%+v", r)
	}
	if n := len([]rune(r.Recommendations[0])); n != maxItem {
		t.Errorf("item length %d", n)
	}
	for name, raw := range map[string]string{
		"not json":       `hello`,
		"no headline":    `{"headline":" ","summary":"s","highlights":[],"concerns":[],"recommendations":["r"]}`,
		"no summary":     `{"headline":"h","summary":"","highlights":[],"concerns":[],"recommendations":["r"]}`,
		"no recs":        `{"headline":"h","summary":"s","highlights":[],"concerns":[],"recommendations":[" "]}`,
		"wrong type":     `{"headline":1,"summary":"s","recommendations":["r"]}`,
		"missing fields": `{}`,
	} {
		if _, err := parseReport(raw); err == nil {
			t.Errorf("%s accepted", name)
		}
	}
}

func TestAIGenerateRetriesInvalidOutputOnce(t *testing.T) {
	var calls atomic.Int32
	var lastUser string
	srv := httptest.NewServer(http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		var body struct{ Messages []chatMessage }
		_ = json.NewDecoder(r.Body).Decode(&body)
		lastUser = body.Messages[1].Content
		n := calls.Add(1)
		content := `{"headline":"","summary":"","recommendations":[]}`
		if n == 2 {
			content = `{"headline":"h","summary":"s","highlights":[],"concerns":[],"recommendations":["r"]}`
		}
		_, _ = w.Write([]byte(chatOK(content)))
	}))
	defer srv.Close()
	g := NewGroq(GroqConfig{APIKey: "k", BaseURL: srv.URL})
	rep, err := aiGenerate(context.Background(), g, testReq, parseReport)
	if err != nil || rep.Headline != "h" || calls.Load() != 2 {
		t.Fatalf("rep=%+v err=%v calls=%d", rep, err, calls.Load())
	}
	if !strings.Contains(lastUser, "headline is empty") {
		t.Errorf("no feedback in the retry: %s", lastUser)
	}
	// Invalid twice: 502, no third call.
	calls.Store(-10)
	if _, err := aiGenerate(context.Background(), g, testReq, func(string) (int, error) { return 0, context.Canceled }); err == nil {
		t.Fatal("expected failure")
	} else if fe, ok := err.(*ForgeError); !ok || fe.Status != 502 || fe.Code != "ai_unavailable" {
		t.Errorf("err=%v", err)
	}
	if calls.Load() != -8 {
		t.Errorf("calls %d", calls.Load()+10)
	}
}

func testLibrary() aiLibrary {
	return aiLibrary{
		Exercises: []libEntry{{Key: "back_squat", ID: "11111111-1111-4111-8111-111111111111"}, {Key: "bench_press", ID: "22222222-2222-4222-8222-222222222222"}},
		Mobility:  []libEntry{{Key: "hip_90_90", ID: "33333333-3333-4333-8333-333333333333"}},
	}
}

func validAIProgram() aiProgram {
	ex := func(key string) aiExercisePrescription {
		return aiExercisePrescription{ExerciseKey: key, Role: "primary", Sets: 3, RepsMin: 5, RepsMax: 8, RestSeconds: 120}
	}
	return aiProgram{
		Name: "Fuerza base", Description: "Programa", DurationWeeks: 8,
		Phases: []aiPhase{
			{Name: "Base", Goals: []string{"técnica"}, StartWeek: 1, EndWeek: 4, MainSetsMin: 3, MainSetsMax: 4, MainRepsMin: 6, MainRepsMax: 10, RirMin: 2, RirMax: 3, AccessorySetsCap: 3, CardioTargetMinutes: 60},
			{Name: "Fuerza", Goals: []string{}, StartWeek: 5, EndWeek: 8, MainSetsMin: 4, MainSetsMax: 5, MainRepsMin: 3, MainRepsMax: 6, RirMin: 1, RirMax: 2, AccessorySetsCap: 2},
		},
		DeloadWeeks: []int{4, 8},
		Templates: []aiTemplate{
			{Name: "Día A", SessionType: "strength", Weekday: 1, EstimatedMinutes: 60, IsLegDemanding: true,
				Exercises: []aiExercisePrescription{ex("back_squat")},
				Cardio:    []aiCardio{{FromWeek: 1, ToWeek: 8, Modality: "bike", Description: "Zona 2", TargetMinutes: 20}}},
			{Name: "Día B", SessionType: "strength", Weekday: 3, Exercises: []aiExercisePrescription{ex("bench_press")}},
			{Name: "Movilidad", SessionType: "mobility", Weekday: 5, Exercises: []aiExercisePrescription{
				{ExerciseKey: "hip_90_90", Role: "accessory", Sets: 2, DurationSeconds: 60, PerSide: true}}},
		},
	}
}

func TestProgramDocumentConversion(t *testing.T) {
	doc, err := programDocument(validAIProgram(), testLibrary(), 2, []string{"strength"})
	if err != nil {
		t.Fatal(err)
	}
	if is := domain.ValidateProgramDocument(doc); is != nil {
		t.Fatal(is)
	}
	if len(doc.Weeks) != 8 || len(doc.Phases) != 2 || doc.Phases[1].PhaseNumber != 2 || doc.Goals[0] != "strength" {
		t.Errorf("%+v", doc)
	}
	w3, w4 := doc.Weeks[2], doc.Weeks[3]
	if w3.IsDeload || w3.PhaseNumber != 1 || !w4.IsDeload || w4.MainSetsMax != 3 || w4.RirMin != 4 || *w4.CardioTargetMinutes != 42 {
		t.Errorf("week rules: %+v %+v", w3, w4)
	}
	if doc.Weeks[4].CardioTargetMinutes != nil {
		t.Error("cardio target 0 must be nil")
	}
	mob := doc.Templates[2].Exercises[0]
	if mob.MobilityExerciseID == nil || mob.ExerciseID != nil || mob.BaseRepsMin != nil || *mob.DurationSeconds != 60 || mob.RestSeconds != nil {
		t.Errorf("mobility entry: %+v", mob)
	}
	if doc.Templates[0].EstimatedMinutes == nil || doc.Templates[1].EstimatedMinutes != nil || len(doc.Templates[0].Cardio) != 1 {
		t.Errorf("templates: %+v", doc.Templates)
	}
}

func TestProgramDocumentRejects(t *testing.T) {
	cases := map[string]func(p *aiProgram){
		"too short":          func(p *aiProgram) { p.DurationWeeks = 3 },
		"too long":           func(p *aiProgram) { p.DurationWeeks = 13 },
		"no phases":          func(p *aiProgram) { p.Phases = nil },
		"gap":                func(p *aiProgram) { p.Phases[1].StartWeek = 6 },
		"short":              func(p *aiProgram) { p.Phases[1].EndWeek = 6 },
		"overlap":            func(p *aiProgram) { p.Phases[1].StartWeek = 4 },
		"unknown exercise":   func(p *aiProgram) { p.Templates[0].Exercises[0].ExerciseKey = "nope" },
		"wrong strength day": func(p *aiProgram) { p.Templates = p.Templates[:1] },
		"empty strength":     func(p *aiProgram) { p.Templates[0].Exercises = nil },
		"bad weekday":        func(p *aiProgram) { p.Templates[0].Weekday = 8 },
		"bad sets":           func(p *aiProgram) { p.Templates[0].Exercises[0].Sets = 0 },
		"reps order":         func(p *aiProgram) { p.Templates[0].Exercises[0].RepsMin = 9 },
		"bad role":           func(p *aiProgram) { p.Templates[0].Exercises[0].Role = "x" },
		"bad session type":   func(p *aiProgram) { p.Templates[2].SessionType = "yoga" },
		"cardio on mobility": func(p *aiProgram) {
			p.Templates[2].Cardio = []aiCardio{{FromWeek: 1, ToWeek: 2, Modality: "run", Description: "x"}}
		},
		"cardio weeks":    func(p *aiProgram) { p.Templates[0].Cardio[0].ToWeek = 9 },
		"cardio modality": func(p *aiProgram) { p.Templates[0].Cardio[0].Modality = "swim" },
		"week rule":       func(p *aiProgram) { p.Phases[0].MainSetsMin, p.Phases[0].MainSetsMax = 5, 3 },
		"blank name":      func(p *aiProgram) { p.Name = "  " },
	}
	for name, mut := range cases {
		p := validAIProgram()
		mut(&p)
		if _, err := programDocument(p, testLibrary(), 2, nil); err == nil {
			t.Errorf("%s accepted", name)
		}
	}
}

func TestProgramSchemaIsStrict(t *testing.T) {
	var check func(path string, n any)
	check = func(path string, n any) {
		m, ok := n.(map[string]any)
		if !ok {
			return
		}
		if m["type"] == "object" {
			props := m["properties"].(map[string]any)
			req := m["required"].([]string)
			if m["additionalProperties"] != false || len(req) != len(props) {
				t.Errorf("%s not strict", path)
			}
		}
		for k, v := range m {
			check(path+"."+k, v)
		}
	}
	check("program", programSchema([]string{"a", "b"}))
	check("report", reportSchema())
	if _, err := json.Marshal(programSchema([]string{"a"})); err != nil {
		t.Fatal(err)
	}
}
