package api

import (
	"bytes"
	"encoding/json"
	"fmt"
	"math"
	"regexp"
	"slices"
	"strings"
	"time"
	"unicode/utf8"

	"forge/server/domain"
)

// fields validates one JSON object. Errors accumulate; call done() at the end.
// Like the earlier zod schemas, nullable fields must be present (null allowed)
// and unknown keys are ignored.
type fields struct {
	m    map[string]json.RawMessage
	path string
	errs *[]string
}

func parseFields(raw []byte) (*fields, error) {
	var m map[string]json.RawMessage
	if err := json.Unmarshal(raw, &m); err != nil || m == nil {
		return nil, invalid("✖ Invalid input: expected object")
	}
	return &fields{m: m, errs: &[]string{}}, nil
}

func (f *fields) fail(name, msg string) {
	*f.errs = append(*f.errs, fmt.Sprintf("✖ %s\n  → at %s%s", msg, f.path, name))
}

func (f *fields) done() error {
	if len(*f.errs) == 0 {
		return nil
	}
	return invalid(strings.Join(*f.errs, "\n"))
}

// get returns the raw value; null reports isNull. Missing is an error.
func (f *fields) get(name string) (raw json.RawMessage, isNull bool, ok bool) {
	raw, ok = f.m[name]
	if !ok {
		f.fail(name, "Invalid input: expected a value, received undefined")
		return nil, false, false
	}
	return raw, bytes.Equal(bytes.TrimSpace(raw), []byte("null")), true
}

func (f *fields) decode(name string, raw json.RawMessage, v any, kind string) bool {
	if err := json.Unmarshal(raw, v); err != nil {
		f.fail(name, "Invalid input: expected "+kind)
		return false
	}
	return true
}

func (f *fields) strValue(name string, raw json.RawMessage, minLen, maxLen int) string {
	var s string
	if !f.decode(name, raw, &s, "string") {
		return ""
	}
	n := utf8.RuneCountInString(s)
	if n < minLen {
		f.fail(name, fmt.Sprintf("Too small: expected string to have >=%d characters", minLen))
	} else if maxLen > 0 && n > maxLen {
		f.fail(name, fmt.Sprintf("Too big: expected string to have <=%d characters", maxLen))
	}
	return s
}

func (f *fields) str(name string, minLen, maxLen int) string {
	raw, isNull, ok := f.get(name)
	if !ok {
		return ""
	}
	if isNull {
		f.fail(name, "Invalid input: expected string, received null")
		return ""
	}
	return f.strValue(name, raw, minLen, maxLen)
}

func (f *fields) nullableStr(name string, maxLen int) *string {
	raw, isNull, ok := f.get(name)
	if !ok || isNull {
		return nil
	}
	s := f.strValue(name, raw, 0, maxLen)
	return &s
}

func (f *fields) number(name string, raw json.RawMessage, lo, hi float64, integer bool) float64 {
	var v float64
	if !f.decode(name, raw, &v, "number") {
		return 0
	}
	switch {
	case integer && v != math.Trunc(v):
		f.fail(name, "Invalid input: expected int, received number")
	case v < lo:
		f.fail(name, fmt.Sprintf("Too small: expected number to be >=%v", lo))
	case v > hi:
		f.fail(name, fmt.Sprintf("Too big: expected number to be <=%v", hi))
	}
	return v
}

func (f *fields) num(name string, lo, hi float64, integer bool) float64 {
	raw, isNull, ok := f.get(name)
	if !ok {
		return 0
	}
	if isNull {
		f.fail(name, "Invalid input: expected number, received null")
		return 0
	}
	return f.number(name, raw, lo, hi, integer)
}

func (f *fields) integer(name string, lo, hi int) int {
	return int(f.num(name, float64(lo), float64(hi), true))
}

func (f *fields) nullableNum(name string, lo, hi float64, integer bool) *float64 {
	raw, isNull, ok := f.get(name)
	if !ok || isNull {
		return nil
	}
	v := f.number(name, raw, lo, hi, integer)
	return &v
}

func (f *fields) nullableInt(name string, lo, hi int) *int {
	v := f.nullableNum(name, float64(lo), float64(hi), true)
	if v == nil {
		return nil
	}
	i := int(*v)
	return &i
}

func (f *fields) enum(name string, values []string) string {
	before := len(*f.errs)
	s := f.str(name, 0, 0)
	if len(*f.errs) == before && !slices.Contains(values, s) {
		f.fail(name, "Invalid option: expected one of "+strings.Join(values, "|"))
	}
	return s
}

func (f *fields) date(name string) Date {
	raw, isNull, ok := f.get(name)
	if !ok {
		return ""
	}
	var s string
	if isNull || !f.decode(name, raw, &s, "string") {
		if isNull {
			f.fail(name, "Invalid input: expected string, received null")
		}
		return ""
	}
	if !domain.IsDate(s) {
		f.fail(name, "Expected yyyy-MM-dd")
	}
	return Date(s)
}

var uuidPattern = regexp.MustCompile(`^([0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[1-8][0-9a-fA-F]{3}-[89abAB][0-9a-fA-F]{3}-[0-9a-fA-F]{12}|00000000-0000-0000-0000-000000000000|ffffffff-ffff-ffff-ffff-ffffffffffff)$`)

func isUUID(s string) bool { return uuidPattern.MatchString(s) }

func (f *fields) uuidValue(name string, raw json.RawMessage) string {
	var s string
	if !f.decode(name, raw, &s, "string") {
		return ""
	}
	if !isUUID(s) {
		f.fail(name, "Invalid UUID")
	}
	return s
}

func (f *fields) uuid(name string) string {
	raw, isNull, ok := f.get(name)
	if !ok {
		return ""
	}
	if isNull {
		f.fail(name, "Invalid input: expected string, received null")
		return ""
	}
	return f.uuidValue(name, raw)
}

func (f *fields) nullableUUID(name string) *string {
	raw, isNull, ok := f.get(name)
	if !ok || isNull {
		return nil
	}
	s := f.uuidValue(name, raw)
	return &s
}

func (f *fields) array(name string, maxItems int) []json.RawMessage {
	raw, isNull, ok := f.get(name)
	if !ok {
		return nil
	}
	var items []json.RawMessage
	if isNull || !f.decode(name, raw, &items, "array") {
		if isNull {
			f.fail(name, "Invalid input: expected array, received null")
		}
		return nil
	}
	if len(items) > maxItems {
		f.fail(name, fmt.Sprintf("Too big: expected array to have <=%d items", maxItems))
	}
	return items
}

func (f *fields) strArray(name string, maxItems, maxLen int) []string {
	out := []string{}
	for i, raw := range f.array(name, maxItems) {
		out = append(out, f.strValue(fmt.Sprintf("%s[%d]", name, i), raw, 0, maxLen))
	}
	return out
}

func (f *fields) uuidArray(name string, maxItems int) []string {
	out := []string{}
	for i, raw := range f.array(name, maxItems) {
		out = append(out, f.uuidValue(fmt.Sprintf("%s[%d]", name, i), raw))
	}
	return out
}

func (f *fields) uuidMatrix(name string, maxRows, maxCols int) [][]string {
	out := [][]string{}
	for i, raw := range f.array(name, maxRows) {
		row := &fields{m: map[string]json.RawMessage{"": raw}, path: fmt.Sprintf("%s%s[%d]", f.path, name, i), errs: f.errs}
		out = append(out, row.uuidArray("", maxCols))
	}
	return out
}

// obj returns the nested object, or nil when it is null and nullable.
func (f *fields) obj(name string, nullable bool) *fields {
	raw, isNull, ok := f.get(name)
	if !ok {
		return nil
	}
	if isNull {
		if !nullable {
			f.fail(name, "Invalid input: expected object, received null")
		}
		return nil
	}
	var m map[string]json.RawMessage
	if err := json.Unmarshal(raw, &m); err != nil || m == nil {
		f.fail(name, "Invalid input: expected object")
		return nil
	}
	return &fields{m: m, path: f.path + name + ".", errs: f.errs}
}

var isoPattern = regexp.MustCompile(`^\d{4}-\d{2}-\d{2}T([01]\d|2[0-3]):[0-5]\d(:[0-5]\d(\.\d+)?)?(Z|[+-]\d{2}:?\d{2})$`)

// instant validates an ISO 8601 date-time with offset.
func (f *fields) instant(name string) string {
	s := f.str(name, 0, 0)
	if s != "" && !isoPattern.MatchString(s) {
		f.fail(name, "Invalid ISO datetime")
	}
	return s
}

const maxClockSkew = 12 * time.Hour

// actionInstant is the client instant of an action; the server clock when it is implausible.
func actionInstant(at string) time.Time {
	n := now()
	m := isoPattern.FindStringSubmatch(at)
	if m == nil {
		return n
	}
	s := at
	if m[2] == "" { // no seconds
		s = at[:16] + ":00" + at[16:]
	}
	if z := s[len(s)-5:]; (z[0] == '+' || z[0] == '-') && !strings.Contains(z, ":") {
		s = s[:len(s)-2] + ":" + s[len(s)-2:]
	}
	t, err := time.Parse(time.RFC3339Nano, s)
	if err != nil {
		return n
	}
	t = t.Truncate(time.Millisecond)
	if d := t.Sub(n); d > maxClockSkew || d < -maxClockSkew {
		return n
	}
	return t
}

// Email as zod validates it: no leading dot, no "..", a dotted domain with a 2+ letter TLD.
var emailPattern = regexp.MustCompile(`^[A-Za-z0-9_'+\-.]*[A-Za-z0-9_+-]@([A-Za-z0-9][A-Za-z0-9\-]*\.)+[A-Za-z]{2,}$`)

func validEmail(s string) bool {
	return emailPattern.MatchString(s) && !strings.HasPrefix(s, ".") && !strings.Contains(s, "..")
}

// boolean is a required true/false value.
func (f *fields) boolean(name string) bool {
	raw, isNull, ok := f.get(name)
	if !ok {
		return false
	}
	var b bool
	if isNull {
		f.fail(name, "Invalid input: expected boolean, received null")
		return false
	}
	f.decode(name, raw, &b, "boolean")
	return b
}

// optionalNullableInt is an integer that may be absent or null (both nil).
func (f *fields) optionalNullableInt(name string, lo, hi int) *int {
	if _, ok := f.m[name]; !ok {
		return nil
	}
	return f.nullableInt(name, lo, hi)
}

// queryDate reads an optional yyyy-MM-dd query parameter; "" when absent.
func queryDate(r *request, name string) (Date, error) {
	v := r.URL.Query().Get(name)
	if v != "" && !domain.IsDate(v) {
		return "", invalid("Expected yyyy-MM-dd: " + name)
	}
	return Date(v), nil
}

// pathDate reads a yyyy-MM-dd path parameter.
func pathDate(r *request, name string) (Date, error) {
	v := r.PathValue(name)
	if !domain.IsDate(v) {
		return "", invalid("Expected yyyy-MM-dd: " + name)
	}
	return Date(v), nil
}
