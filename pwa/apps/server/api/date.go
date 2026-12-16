package api

import (
	"fmt"
	"time"

	"forge/server/domain"

	"github.com/jackc/pgx/v5/pgtype"
)

// Date is a calendar date (yyyy-MM-dd) mapped to Postgres date.
type Date string

func (d *Date) ScanDate(v pgtype.Date) error {
	if !v.Valid {
		return fmt.Errorf("null date")
	}
	*d = Date(domain.FormatDate(v.Time))
	return nil
}

func (d Date) DateValue() (pgtype.Date, error) {
	t, ok := domain.ParseDate(string(d))
	if !ok {
		return pgtype.Date{}, fmt.Errorf("invalid date %q", string(d))
	}
	return pgtype.Date{Time: t, Valid: true}, nil
}

// iso formats an instant like JavaScript's Date.toISOString.
func iso(t time.Time) string { return t.UTC().Format("2006-01-02T15:04:05.000Z") }

func isoPtr(t *time.Time) *string {
	if t == nil {
		return nil
	}
	s := iso(*t)
	return &s
}

// now is the server clock at millisecond precision, as stored by the earlier server.
func now() time.Time { return time.Now().Truncate(time.Millisecond) }
