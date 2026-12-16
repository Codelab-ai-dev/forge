package api

import (
	"encoding/csv"
	"strings"
	"testing"
)

func TestTokenLinkAndHash(t *testing.T) {
	if got := tokenLink("https://forge.example.com/", "verify-email", "tok"); got != "https://forge.example.com/verify-email?token=tok" {
		t.Errorf("link %q", got)
	}
	h := tokenHash("tok")
	if len(h) != 64 || h == "tok" || h != tokenHash("tok") || h == tokenHash("tok2") {
		t.Errorf("hash %q", h)
	}
}

func TestCSVCell(t *testing.T) {
	for in, want := range map[string]string{"Squat": "Squat", "=1+1": "'=1+1", "@x": "'@x", "-5": "'-5", "": ""} {
		if got := csvCell(in); got != want {
			t.Errorf("csvCell(%q)=%q want %q", in, got, want)
		}
	}
	var b strings.Builder
	w := csv.NewWriter(&b)
	_ = w.Write([]string{"a,b", `say "hi"`, "line\nbreak"})
	w.Flush()
	rec, err := csv.NewReader(strings.NewReader(b.String())).Read()
	if err != nil || rec[0] != "a,b" || rec[1] != `say "hi"` || rec[2] != "line\nbreak" {
		t.Errorf("round trip %v %v", rec, err)
	}
}

func TestFmtNum(t *testing.T) {
	f := func(v float64) *float64 { return &v }
	for _, c := range []struct {
		v    *float64
		want string
	}{{nil, ""}, {f(60), "60"}, {f(62.5), "62.5"}, {f(7.125), "7.125"}} {
		if got := fmtNum(c.v); got != c.want {
			t.Errorf("fmtNum=%q want %q", got, c.want)
		}
	}
}

func TestRewriteRow(t *testing.T) {
	var prog tableSpec
	for _, s := range exportTables {
		if s.name == "training_programs" {
			prog = s
		}
	}
	row := map[string]any{"athlete_id": "other", "owner_user_id": nil, "assigned_by_user_id": "coach"}
	if err := rewriteRow(prog, row, "me", "myathlete"); err != nil {
		t.Fatal(err)
	}
	if row["athlete_id"] != "myathlete" || row["assigned_by_user_id"] != "me" || row["owner_user_id"] != nil {
		t.Errorf("rewritten: %v", row)
	}
	if err := rewriteRow(prog, map[string]any{"athlete_id": "x"}, "me", ""); err == nil {
		t.Error("athlete row without athlete accepted")
	}
}

func TestRequestID(t *testing.T) {
	if !saneRequestID.MatchString("abc-123_X.y") || saneRequestID.MatchString("bad id\r\n") || saneRequestID.MatchString("") {
		t.Error("request id validation")
	}
}
