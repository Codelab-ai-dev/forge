package api

import (
	"context"
	"errors"
	"strconv"
	"time"

	"forge/server/domain"

	"github.com/jackc/pgx/v5"
)

// loadSQL converts a set's weight to the athlete's unit ($unit is the
// placeholder of that unit) in SQL, so volumes can be summed there.
func loadSQL(unitParam string) string {
	return `case when st.weight is null then null when st.unit = ` + unitParam + ` then st.weight
		when st.unit = 'kg' then st.weight / ` + strconv.FormatFloat(domain.KgPerLb, 'f', -1, 64) + `
		else st.weight * ` + strconv.FormatFloat(domain.KgPerLb, 'f', -1, 64) + ` end`
}

// preferredUnit is the unit loads are reported in.
func preferredUnit(a *athleteDto) string { return a.PreferredUnit }

func opt(v *float64) *float64 {
	if v == nil {
		return nil
	}
	r := domain.Round1(*v)
	return &r
}

type exerciseProgressSummary struct {
	ExerciseID      string   `json:"exerciseId"`
	Name            string   `json:"name"`
	LoadType        string   `json:"loadType"`
	Unit            string   `json:"unit"`
	Sessions        int      `json:"sessions"`
	LastPerformedOn Date     `json:"lastPerformedOn"`
	MaxWeight       *float64 `json:"maxWeight"`
	BestE1rm        *float64 `json:"bestE1rm"`
}

// exerciseSummaries aggregates, per exercise, the completed sets of sessions
// that were not cancelled. Weights are in the athlete's unit.
func (s *Server) exerciseSummaries(r *request) (any, error) {
	a, err := r.athlete(s.db)
	if err != nil {
		return nil, err
	}
	unit := preferredUnit(a)
	rows, err := s.db.Query(r.Context(), `select e.exercise_id, x.name, x.load_type, count(distinct ws.id), max(ws.performed_on),
		max(w) filter (where w > 0 and st.reps is not null),
		max(w * (1 + st.reps / 30.0)) filter (where x.allows_one_rep_max_estimate and w > 0 and st.reps between 1 and 12)
		from workout_sets st
		join workout_session_exercises e on e.id = st.session_exercise_id
		join workout_sessions ws on ws.id = e.session_id
		join exercises x on x.id = e.exercise_id
		cross join lateral (select `+loadSQL("$2")+` as w) l
		where ws.athlete_id = $1 and ws.status <> 'cancelled' and st.status = 'completed'
		group by e.exercise_id, x.name, x.load_type
		order by max(ws.performed_on) desc, max(ws.started_at) desc, x.name`, a.ID, unit)
	return collect(rows, err, func(row pgx.Row) (exerciseProgressSummary, error) {
		var v exerciseProgressSummary
		err := row.Scan(&v.ExerciseID, &v.Name, &v.LoadType, &v.Sessions, &v.LastPerformedOn, &v.MaxWeight, &v.BestE1rm)
		v.Unit, v.MaxWeight, v.BestE1rm = unit, opt(v.MaxWeight), opt(v.BestE1rm)
		return v, err
	})
}

type progressPoint struct {
	SessionID   string   `json:"sessionId"`
	PerformedOn Date     `json:"performedOn"`
	TopWeight   *float64 `json:"topWeight"`
	TopReps     *int     `json:"topReps"`
	E1rm        *float64 `json:"e1rm"`
	Volume      float64  `json:"volume"`
	Sets        int      `json:"sets"`
}

type personalRecord struct {
	Type        string   `json:"type"`
	Value       float64  `json:"value"`
	Weight      *float64 `json:"weight"`
	Reps        *int     `json:"reps"`
	Unit        string   `json:"unit"`
	PerformedOn Date     `json:"performedOn"`
	SessionID   string   `json:"sessionId"`
}

const maxProgressPoints = 100

// exerciseProgress is the history of one exercise: points per session and
// personal records, computed from the completed sets.
func (s *Server) exerciseProgress(r *request) (any, error) {
	a, err := r.athlete(s.db)
	if err != nil {
		return nil, err
	}
	id, err := r.param("id")
	if err != nil {
		return nil, err
	}
	ctx := r.Context()
	unit := preferredUnit(a)
	sum := exerciseProgressSummary{ExerciseID: id, Unit: unit}
	var allows bool
	err = s.db.QueryRow(ctx, `select name, load_type, allows_one_rep_max_estimate from exercises
		where id = $1 and (owner_user_id is null or owner_user_id = (select user_id from athletes where id = $2))`, id, a.ID).
		Scan(&sum.Name, &sum.LoadType, &allows)
	if errors.Is(err, pgx.ErrNoRows) {
		return nil, notFound("Exercise")
	}
	if err != nil {
		return nil, err
	}

	rows, err := s.db.Query(ctx, `select ws.id, ws.performed_on, ws.started_at, `+loadSQL("$3")+`, st.reps
		from workout_sets st
		join workout_session_exercises e on e.id = st.session_exercise_id
		join workout_sessions ws on ws.id = e.session_id
		where ws.athlete_id = $1 and e.exercise_id = $2 and ws.status <> 'cancelled' and st.status = 'completed'`,
		a.ID, id, unit)
	samples, err := collect(rows, err, func(row pgx.Row) (domain.SetSample, error) {
		var v domain.SetSample
		var on Date
		var started time.Time
		err := row.Scan(&v.SessionID, &on, &started, &v.Weight, &v.Reps)
		v.PerformedOn, v.StartedAt = string(on), started.UnixNano()
		return v, err
	})
	if err != nil {
		return nil, err
	}
	st := domain.BuildProgress(samples, allows, maxProgressPoints)
	sum.Sessions, sum.LastPerformedOn = st.Sessions, Date(st.LastPerformedOn)
	sum.MaxWeight, sum.BestE1rm = opt(st.MaxWeight), opt(st.BestE1RM)

	points := make([]progressPoint, len(st.Points))
	for i, p := range st.Points {
		points[i] = progressPoint{SessionID: p.SessionID, PerformedOn: Date(p.PerformedOn), TopWeight: opt(p.TopWeight),
			TopReps: p.TopReps, E1rm: opt(p.E1RM), Volume: domain.Round1(p.Volume), Sets: p.Sets}
	}
	records := make([]personalRecord, len(st.Records))
	for i, rec := range st.Records {
		w, reps := domain.Round1(rec.Weight), rec.Reps
		records[i] = personalRecord{Type: rec.Type, Value: domain.Round1(rec.Value), Weight: &w, Reps: &reps, Unit: unit,
			PerformedOn: Date(rec.PerformedOn), SessionID: rec.SessionID}
	}
	return map[string]any{"summary": sum, "points": points, "records": records}, nil
}

type weeklyProgress struct {
	WeekStart        Date    `json:"weekStart"`
	Volume           float64 `json:"volume"`
	Unit             string  `json:"unit"`
	CompletedSets    int     `json:"completedSets"`
	StrengthSessions int     `json:"strengthSessions"`
	CardioMinutes    int     `json:"cardioMinutes"`
	Scheduled        int     `json:"scheduled"`
	Done             int     `json:"done"`
}

// weeklyProgress buckets the last N ISO weeks (Monday start), oldest first,
// ending with the week of `today` (the client's local date), or of the
// server's UTC date when the client does not send it.
func (s *Server) weeklyProgress(r *request) (any, error) {
	a, err := r.athlete(s.db)
	if err != nil {
		return nil, err
	}
	weeks := 12
	if v := r.URL.Query().Get("weeks"); v != "" {
		n, err := strconv.Atoi(v)
		if err != nil || n < 1 || n > 52 {
			return nil, invalid("weeks must be an integer from 1 to 52")
		}
		weeks = n
	}
	today := domain.FormatDate(now())
	if v := r.URL.Query().Get("today"); v != "" {
		if !domain.IsDate(v) {
			return nil, invalid("today must be yyyy-MM-dd")
		}
		today = v
	}
	return computeWeeklyProgress(r.Context(), s.db, a, today, weeks)
}

// computeWeeklyProgress buckets the last `weeks` ISO weeks ending with the week of `today`, oldest first.
func computeWeeklyProgress(ctx context.Context, db DB, a *athleteDto, today string, weeks int) ([]weeklyProgress, error) {
	thisMonday := domain.AddDays(today, -(domain.IsoWeekday(today) - 1))
	first := domain.AddDays(thisMonday, -7*(weeks-1))

	out := make([]weeklyProgress, weeks)
	index := map[string]int{}
	for i := range out {
		start := domain.AddDays(first, 7*i)
		out[i] = weeklyProgress{WeekStart: Date(start), Unit: preferredUnit(a)}
		index[start] = i
	}
	unit := preferredUnit(a)

	// Strength work: completed sets with weight and reps (sessions not cancelled).
	vals, err := weekValues(db.Query(ctx, `select date_trunc('week', ws.performed_on)::date,
		coalesce(sum(w * st.reps) filter (where w is not null and st.reps is not null), 0)::float8,
		(count(*) filter (where w is not null and st.reps is not null))::float8
		from workout_sessions ws
		join workout_session_exercises e on e.session_id = ws.id
		join workout_sets st on st.session_exercise_id = e.id and st.status = 'completed'
		cross join lateral (select `+loadSQL("$3")+` as w) l
		where ws.athlete_id = $1 and ws.performed_on >= $2::date and ws.status <> 'cancelled'
		group by 1`, a.ID, first, unit))
	if err != nil {
		return nil, err
	}
	for week, v := range vals {
		if i, ok := index[week]; ok {
			out[i].Volume, out[i].CompletedSets = domain.Round1(v[0]), int(v[1])
		}
	}
	// Finished strength sessions.
	vals, err = weekValues(db.Query(ctx, `select date_trunc('week', performed_on)::date, count(*)::float8, 0::float8
		from workout_sessions where athlete_id = $1 and performed_on >= $2::date and session_type = 'strength'
		and status in ('completed', 'partial') group by 1`, a.ID, first))
	if err != nil {
		return nil, err
	}
	for week, v := range vals {
		if i, ok := index[week]; ok {
			out[i].StrengthSessions = int(v[0])
		}
	}
	// Cardio minutes.
	vals, err = weekValues(db.Query(ctx, `select date_trunc('week', performed_on)::date,
		round(sum(duration_seconds) / 60.0)::float8, 0::float8
		from cardio_sessions where athlete_id = $1 and performed_on >= $2::date group by 1`, a.ID, first))
	if err != nil {
		return nil, err
	}
	for week, v := range vals {
		if i, ok := index[week]; ok {
			out[i].CardioMinutes = int(v[0])
		}
	}
	// Plan adherence in the active program's current cycle (rest days are not sessions).
	vals, err = weekValues(db.Query(ctx, `select date_trunc('week', sw.scheduled_date)::date, count(*)::float8,
		(count(*) filter (where sw.status in ('completed', 'partial')))::float8
		from scheduled_workouts sw join training_programs p on p.id = sw.program_id and p.cycle = sw.cycle
		where p.athlete_id = $1 and p.status = 'active' and sw.session_type <> 'rest' and sw.scheduled_date >= $2::date
		group by 1`, a.ID, first))
	if err != nil {
		return nil, err
	}
	for week, v := range vals {
		if i, ok := index[week]; ok {
			out[i].Scheduled, out[i].Done = int(v[0]), int(v[1])
		}
	}
	return out, nil
}

// weekValues reads rows of (Monday, value, value) into a map keyed by the Monday.
func weekValues(rows pgx.Rows, err error) (map[string][2]float64, error) {
	if err != nil {
		return nil, err
	}
	out := map[string][2]float64{}
	var week Date
	var a, b float64
	_, err = pgx.ForEachRow(rows, []any{&week, &a, &b}, func() error {
		out[string(week)] = [2]float64{a, b}
		return nil
	})
	return out, err
}

type historySession struct {
	ID              string  `json:"id"`
	NameSnapshot    string  `json:"nameSnapshot"`
	SessionType     string  `json:"sessionType"`
	PerformedOn     Date    `json:"performedOn"`
	Status          string  `json:"status"`
	DurationSeconds *int    `json:"durationSeconds"`
	CompletedSets   int     `json:"completedSets"`
	Volume          float64 `json:"volume"`
	Unit            string  `json:"unit"`
	Notes           *string `json:"notes"`
}

// historySessions pages finished sessions newest first by (performed date, id);
// the cursor is before (+ optional beforeId to continue inside a date).
func (s *Server) historySessions(r *request) (any, error) {
	a, err := r.athlete(s.db)
	if err != nil {
		return nil, err
	}
	before, err := queryDate(r, "before")
	if err != nil {
		return nil, err
	}
	limit := 20
	if v := r.URL.Query().Get("limit"); v != "" {
		n, err := strconv.Atoi(v)
		if err != nil || n < 1 || n > 50 {
			return nil, invalid("limit must be an integer from 1 to 50")
		}
		limit = n
	}
	var beforeArg, beforeIDArg any
	if before != "" {
		beforeArg = before
	}
	if v := r.URL.Query().Get("beforeId"); v != "" {
		if before == "" || !isUUID(v) {
			return nil, invalid("beforeId must be a uuid and needs before")
		}
		beforeIDArg = v
	}
	unit := preferredUnit(a)
	rows, err := s.db.Query(r.Context(), `select ws.id, ws.name_snapshot, ws.session_type, ws.performed_on, ws.status,
		case when ws.ended_at is null then null
			else greatest(0, floor(extract(epoch from ws.ended_at - ws.started_at))::int - ws.paused_total_seconds) end,
		coalesce(t.sets, 0), coalesce(t.volume, 0), ws.notes
		from (select * from workout_sessions where athlete_id = $1 and status in ('completed', 'partial', 'cancelled')
			and ($2::date is null or performed_on < $2::date
				or ($5::uuid is not null and performed_on = $2::date and id < $5::uuid))
			order by performed_on desc, id desc limit $3) ws
		left join lateral (select count(*) as sets, sum(w * st.reps) as volume
			from workout_session_exercises e
			join workout_sets st on st.session_exercise_id = e.id and st.status = 'completed'
			cross join lateral (select `+loadSQL("$4")+` as w) l
			where e.session_id = ws.id and w is not null and st.reps is not null) t on true
		order by ws.performed_on desc, ws.id desc`, a.ID, beforeArg, limit, unit, beforeIDArg)
	return collect(rows, err, func(row pgx.Row) (historySession, error) {
		var h historySession
		err := row.Scan(&h.ID, &h.NameSnapshot, &h.SessionType, &h.PerformedOn, &h.Status, &h.DurationSeconds,
			&h.CompletedSets, &h.Volume, &h.Notes)
		h.Unit, h.Volume = unit, domain.Round1(h.Volume)
		return h, err
	})
}
