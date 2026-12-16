package domain

import (
	"math"
	"slices"
	"testing"
)

func f(v float64) *float64 { return &v }
func n(v int) *int         { return &v }

func TestAssessRecovery(t *testing.T) {
	cases := []struct {
		name    string
		in      RecoveryAnswers
		status  string
		reasons []string
	}{
		{"nothing answered", RecoveryAnswers{}, RecoveryNormal, []string{}},
		{"good day", RecoveryAnswers{SleepHours: f(8), SleepQuality: n(4), Energy: n(4), Fatigue: n(2), Soreness: n(3), Stress: n(2)}, RecoveryNormal, []string{}},
		{"boundaries stay normal", RecoveryAnswers{SleepHours: f(6.5), SleepQuality: n(3), Energy: n(3), Fatigue: n(3), Soreness: n(5), Stress: n(3)}, RecoveryNormal, []string{}},
		{"short sleep", RecoveryAnswers{SleepHours: f(6.4)}, RecoveryCaution, []string{"shortSleep"}},
		{"five hours is short, not very short", RecoveryAnswers{SleepHours: f(5)}, RecoveryCaution, []string{"shortSleep"}},
		{"very short sleep", RecoveryAnswers{SleepHours: f(4.9)}, RecoveryPriority, []string{"veryShortSleep"}},
		{"soreness 6", RecoveryAnswers{Soreness: n(6)}, RecoveryCaution, []string{"soreness"}},
		{"soreness 7", RecoveryAnswers{Soreness: n(7)}, RecoveryCaution, []string{"soreness"}},
		{"severe soreness", RecoveryAnswers{Soreness: n(8)}, RecoveryPriority, []string{"severeSoreness"}},
		{"joint discomfort only", RecoveryAnswers{JointDiscomfort: true}, RecoveryCaution, []string{"jointDiscomfort"}},
		{"alters movement without discomfort is ignored", RecoveryAnswers{DiscomfortAltersMovement: true}, RecoveryNormal, []string{}},
		{"movement limited", RecoveryAnswers{JointDiscomfort: true, DiscomfortAltersMovement: true}, RecoveryPriority, []string{"movementLimited", "jointDiscomfort"}},
		{"two cautions", RecoveryAnswers{Energy: n(2), Stress: n(4)}, RecoveryCaution, []string{"lowEnergy", "highStress"}},
		{"three cautions escalate", RecoveryAnswers{SleepQuality: n(1), Energy: n(2), Fatigue: n(5)}, RecoveryPriority, []string{"poorSleepQuality", "lowEnergy", "highFatigue"}},
		{"priority reasons come first", RecoveryAnswers{SleepHours: f(5.5), Soreness: n(9), JointDiscomfort: true, DiscomfortAltersMovement: true},
			RecoveryPriority, []string{"movementLimited", "severeSoreness", "shortSleep", "jointDiscomfort"}},
		{"all in order", RecoveryAnswers{SleepHours: f(3), SleepQuality: n(1), Energy: n(1), Fatigue: n(5), Soreness: n(10), Stress: n(5), JointDiscomfort: true, DiscomfortAltersMovement: true},
			RecoveryPriority, []string{"movementLimited", "veryShortSleep", "severeSoreness", "poorSleepQuality", "lowEnergy", "highFatigue", "highStress", "jointDiscomfort"}},
	}
	for _, c := range cases {
		status, reasons := AssessRecovery(c.in)
		if status != c.status || !slices.Equal(reasons, c.reasons) {
			t.Errorf("%s: got %s %v, want %s %v", c.name, status, reasons, c.status, c.reasons)
		}
	}
}

func TestE1RMAndConversion(t *testing.T) {
	if e, ok := E1RM(100, 5); !ok || math.Abs(e-100*(1+5.0/30)) > 1e-9 {
		t.Errorf("e1rm 100x5 = %v %v", e, ok)
	}
	for _, c := range [][2]float64{{100, 0}, {100, 13}, {0, 5}, {-5, 5}} {
		if _, ok := E1RM(c[0], int(c[1])); ok {
			t.Errorf("e1rm %v accepted", c)
		}
	}
	if _, ok := E1RM(50, 12); !ok {
		t.Error("12 reps must count")
	}
	if got := Round1(ConvertWeight(100, "lb", "kg")); got != 45.4 {
		t.Errorf("100 lb = %v kg", got)
	}
	if got := Round1(ConvertWeight(45.359237, "kg", "lb")); got != 100 {
		t.Errorf("kg to lb = %v", got)
	}
	if ConvertWeight(60, "kg", "kg") != 60 {
		t.Error("same unit must not change")
	}
}

func TestBuildProgress(t *testing.T) {
	w := func(v float64) *float64 { return &v }
	sets := []SetSample{
		{SessionID: "b", PerformedOn: "2026-01-08", StartedAt: 2, Weight: w(60), Reps: n(5)},
		{SessionID: "a", PerformedOn: "2026-01-01", StartedAt: 1, Weight: w(50), Reps: n(10)},
		{SessionID: "a", PerformedOn: "2026-01-01", StartedAt: 1, Weight: w(50), Reps: n(8)},
		{SessionID: "a", PerformedOn: "2026-01-01", StartedAt: 1, Weight: nil, Reps: n(15)},
		{SessionID: "b", PerformedOn: "2026-01-08", StartedAt: 2, Weight: w(60), Reps: n(5)},
	}
	st := BuildProgress(sets, true, 100)
	if st.Sessions != 2 || st.LastPerformedOn != "2026-01-08" || *st.MaxWeight != 60 {
		t.Fatalf("stats %+v", st)
	}
	a, b := st.Points[0], st.Points[1]
	if a.SessionID != "a" || a.Sets != 3 || a.Volume != 50*10+50*8 || *a.TopWeight != 50 || *a.TopReps != 10 {
		t.Errorf("point a %+v", a)
	}
	if b.Volume != 600 || b.Sets != 2 {
		t.Errorf("point b %+v", b)
	}
	// Records: maxWeight, e1rm, then reps per load heaviest first.
	var types []string
	for _, r := range st.Records {
		types = append(types, r.Type)
	}
	if !slices.Equal(types, []string{"maxWeight", "estimatedOneRepMax", "maxRepsAtWeight", "maxRepsAtWeight"}) {
		t.Fatalf("records %v", types)
	}
	if st.Records[2].Weight != 60 || st.Records[3].Weight != 50 || st.Records[3].Reps != 10 {
		t.Errorf("rep records %+v", st.Records[2:])
	}
	if got := BuildProgress(sets, false, 1); got.BestE1RM != nil || len(got.Points) != 1 || got.Points[0].SessionID != "b" {
		t.Errorf("no e1rm / point cap: %+v", got)
	}
}
