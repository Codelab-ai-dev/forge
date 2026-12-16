package api

import (
	"context"
	"strings"
	"testing"
	"time"
)

func TestActionInstant(t *testing.T) {
	n := time.Now()
	at := n.Add(-time.Hour).UTC().Truncate(time.Millisecond)
	if got := actionInstant(at.Format("2006-01-02T15:04:05.000Z")); !got.Equal(at) {
		t.Errorf("plausible client instant not kept: %v", got)
	}
	if got := actionInstant(n.Add(-13 * time.Hour).Format(time.RFC3339)); got.Sub(n).Abs() > time.Second {
		t.Errorf("implausible instant not replaced by the server clock: %v", got)
	}
	if got := actionInstant("yesterday"); got.Sub(n).Abs() > time.Second {
		t.Errorf("invalid instant: %v", got)
	}
	off := n.Add(-time.Minute).In(time.FixedZone("x", -6*3600)).Format("2006-01-02T15:04-07:00")
	if got := actionInstant(off); got.Sub(n).Abs() > 2*time.Minute {
		t.Errorf("offset without seconds: %q → %v", off, got)
	}
}

func TestValidation(t *testing.T) {
	f, err := parseFields([]byte(`{"id":"0190f5c1-0000-7000-8000-000000000000","at":"2026-12-15T10:00:00.000Z",
		"sessionId":"0190f5c1-0000-7000-8000-000000000000","type":"completeSet","sessionExerciseId":"0190f5c1-0000-7000-8000-000000000000",
		"setId":null,"newSetId":"0190f5c1-0000-7000-8000-000000000000","weight":60.5,"unit":"kg","reps":10.0,
		"durationSeconds":null,"distanceMeters":null}`))
	if err != nil {
		t.Fatal(err)
	}
	m, err := parseMutation(f)
	if err != nil || *m.Weight != 60.5 || *m.Reps != 10 || m.SetID != nil || *m.Unit != "kg" {
		t.Fatalf("valid completeSet refused: %v %+v", err, m)
	}

	for name, body := range map[string]string{
		"missing nullable": `{"id":"0190f5c1-0000-7000-8000-000000000000","at":"2026-12-15T10:00:00Z","sessionId":"0190f5c1-0000-7000-8000-000000000000","type":"logSoccer","scheduledId":"0190f5c1-0000-7000-8000-000000000000","performedOn":"2026-12-15","kind":"teamTraining","durationSeconds":600,"rpe":7}`,
		"fractional int":   `{"id":"0190f5c1-0000-7000-8000-000000000000","at":"2026-12-15T10:00:00Z","sessionId":"0190f5c1-0000-7000-8000-000000000000","type":"startRest","seconds":1.5}`,
		"bad date":         `{"id":"0190f5c1-0000-7000-8000-000000000000","at":"2026-12-15T10:00:00Z","sessionId":"0190f5c1-0000-7000-8000-000000000000","type":"moveScheduled","scheduledId":"0190f5c1-0000-7000-8000-000000000000","date":"2026-02-30"}`,
		"bad uuid":         `{"id":"nope","at":"2026-12-15T10:00:00Z","sessionId":"0190f5c1-0000-7000-8000-000000000000","type":"pause"}`,
	} {
		f, _ := parseFields([]byte(body))
		if _, err := parseMutation(f); err == nil {
			t.Errorf("%s: accepted", name)
		}
	}
}

func TestPasswords(t *testing.T) {
	ctx := context.Background()
	h, err := hashPassword(ctx, "correct horse battery")
	if err != nil || !strings.HasPrefix(h, "scrypt$131072$8$1$") {
		t.Fatalf("hash %q: %v", h, err)
	}
	if ok, _ := verifyPassword(ctx, "correct horse battery", h); !ok {
		t.Error("right password refused")
	}
	if ok, _ := verifyPassword(ctx, "wrong horse battery", h); ok {
		t.Error("wrong password accepted")
	}
	if ok, _ := verifyPassword(ctx, "x", "scrypt$99999999$8$1$AA$AA"); ok {
		t.Error("absurd cost accepted")
	}
	if !validEmail("a.b+c@example.co") || validEmail(".a@example.com") || validEmail("a..b@example.com") || validEmail("a@b") {
		t.Error("email rules")
	}
}

func TestNewMutationValidation(t *testing.T) {
	const id = `"id":"0190f5c1-0000-7000-8000-000000000000","at":"2026-12-15T10:00:00Z","sessionId":"0190f5c1-0000-7000-8000-000000000000"`
	const u = "0190f5c1-0000-7000-8000-000000000001"
	ok := map[string]string{
		"rir absent":   `{` + id + `,"type":"completeSet","sessionExerciseId":"` + u + `","setId":null,"newSetId":"` + u + `","weight":null,"unit":null,"reps":null,"durationSeconds":null,"distanceMeters":null}`,
		"rir null":     `{` + id + `,"type":"completeSet","sessionExerciseId":"` + u + `","setId":null,"newSetId":"` + u + `","weight":null,"unit":null,"reps":null,"durationSeconds":null,"distanceMeters":null,"rir":null}`,
		"rir 10":       `{` + id + `,"type":"completeSet","sessionExerciseId":"` + u + `","setId":null,"newSetId":"` + u + `","weight":null,"unit":null,"reps":null,"durationSeconds":null,"distanceMeters":null,"rir":10}`,
		"set note":     `{` + id + `,"type":"setNote","setId":"` + u + `","notes":"hard"}`,
		"cleared note": `{` + id + `,"type":"sessionNote","notes":null}`,
		"substitute":   `{` + id + `,"type":"substituteExercise","sessionExerciseId":"` + u + `","exerciseId":"` + u + `"}`,
	}
	for name, body := range ok {
		f, _ := parseFields([]byte(body))
		if _, err := parseMutation(f); err != nil {
			t.Errorf("%s: refused: %v", name, err)
		}
	}
	bad := map[string]string{
		"rir 11":        `{` + id + `,"type":"completeSet","sessionExerciseId":"` + u + `","setId":null,"newSetId":"` + u + `","weight":null,"unit":null,"reps":null,"durationSeconds":null,"distanceMeters":null,"rir":11}`,
		"rir fraction":  `{` + id + `,"type":"completeSet","sessionExerciseId":"` + u + `","setId":null,"newSetId":"` + u + `","weight":null,"unit":null,"reps":null,"durationSeconds":null,"distanceMeters":null,"rir":1.5}`,
		"note missing":  `{` + id + `,"type":"sessionNote"}`,
		"set note long": `{` + id + `,"type":"setNote","setId":"` + u + `","notes":"` + strings.Repeat("x", 501) + `"}`,
		"no exercise":   `{` + id + `,"type":"substituteExercise","sessionExerciseId":"` + u + `"}`,
	}
	for name, body := range bad {
		f, _ := parseFields([]byte(body))
		if _, err := parseMutation(f); err == nil {
			t.Errorf("%s: accepted", name)
		}
	}
}
