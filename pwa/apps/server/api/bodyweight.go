package api

import (
	"errors"

	"github.com/jackc/pgx/v5"
)

// listMeasurements are the weighed measurements, oldest first, optionally from a date.
func (s *Server) listMeasurements(r *request) (any, error) {
	a, err := r.athlete(s.db)
	if err != nil {
		return nil, err
	}
	from, err := queryDate(r, "from")
	if err != nil {
		return nil, err
	}
	var fromArg any
	if from != "" {
		fromArg = from
	}
	rows, err := s.db.Query(r.Context(), `select id, measured_on, weight_kg from athlete_measurements
		where athlete_id = $1 and weight_kg is not null and ($2::date is null or measured_on >= $2::date)
		order by measured_on, created_at`, a.ID, fromArg)
	return collect(rows, err, func(row pgx.Row) (measurementDto, error) {
		var m measurementDto
		return m, row.Scan(&m.ID, &m.MeasuredOn, &m.WeightKg)
	})
}

// addMeasurement records the weight of a day; a second weight on the same
// date replaces the first.
func (s *Server) addMeasurement(r *request) (any, error) {
	a, err := r.athlete(s.db)
	if err != nil {
		return nil, err
	}
	f, err := r.body()
	if err != nil {
		return nil, err
	}
	on := f.date("measuredOn")
	kg := f.num("weightKg", 20, 400, false)
	if err := f.done(); err != nil {
		return nil, err
	}
	ctx := r.Context()
	return inTx(ctx, s.db, func(tx DB) (any, error) {
		// Serializes concurrent writes of one athlete's day (there is no unique key).
		if _, err := tx.Exec(ctx, `select pg_advisory_xact_lock(hashtextextended($1, 0))`, a.ID+string(on)); err != nil {
			return nil, err
		}
		var m measurementDto
		err := tx.QueryRow(ctx, `update athlete_measurements set weight_kg = $3, updated_at = $4, edited_at = $4
			where id = (select id from athlete_measurements where athlete_id = $1 and measured_on = $2
				order by weight_kg is not null desc, created_at desc limit 1)
			returning id, measured_on, weight_kg`, a.ID, on, kg, now()).Scan(&m.ID, &m.MeasuredOn, &m.WeightKg)
		if errors.Is(err, pgx.ErrNoRows) {
			err = tx.QueryRow(ctx, `insert into athlete_measurements (id, athlete_id, measured_on, weight_kg)
				values ($1, $2, $3, $4) returning id, measured_on, weight_kg`, newID(), a.ID, on, kg).
				Scan(&m.ID, &m.MeasuredOn, &m.WeightKg)
		}
		if err != nil {
			return nil, err
		}
		return created{m}, nil
	})
}

// deleteMeasurement removes one of the athlete's own measurements.
func (s *Server) deleteMeasurement(r *request) (any, error) {
	a, err := r.athlete(s.db)
	if err != nil {
		return nil, err
	}
	id, err := r.param("id")
	if err != nil {
		return nil, err
	}
	tag, err := s.db.Exec(r.Context(), `delete from athlete_measurements where id = $1 and athlete_id = $2`, id, a.ID)
	if err != nil {
		return nil, err
	}
	if tag.RowsAffected() == 0 {
		return nil, notFound("Measurement")
	}
	return map[string]bool{"ok": true}, nil
}
