package api

import (
	"context"

	"forge/server/domain"
	"forge/server/store"

	"github.com/jackc/pgx/v5"
)

var newID = store.NewID

// EnsureLibraries inserts the built-in exercise and mobility libraries.
// Idempotent: rows are matched by seed key and existing rows are never overwritten.
func EnsureLibraries(ctx context.Context, db DB) error {
	_, err := inTx(ctx, db, func(tx DB) (struct{}, error) {
		ids, err := idsBySeedKey(ctx, tx, "exercises")
		if err != nil {
			return struct{}{}, err
		}
		for _, s := range domain.ExerciseSeeds {
			if _, ok := ids[s.Key]; ok {
				continue
			}
			id := newID()
			secondary := s.SecondaryMuscles
			if secondary == nil {
				secondary = []string{}
			}
			if _, err := tx.Exec(ctx, `insert into exercises (id, seed_key, name, category, body_region, primary_muscles,
				secondary_muscles, load_type, is_unilateral, allows_one_rep_max_estimate, instructions)
				values ($1, $2, $3, $4, $5, $6, $7, $8, $9, $10, $11)`, id, s.Key, s.Name, s.Category, s.Region,
				s.PrimaryMuscles, secondary, s.LoadType, s.IsUnilateral, s.AllowsOneRepMaxEstimate, s.Instructions); err != nil {
				return struct{}{}, err
			}
			ids[s.Key] = id
		}
		for _, s := range domain.ExerciseSeeds {
			for _, alt := range s.Alternatives {
				a, ok1 := ids[s.Key]
				b, ok2 := ids[alt]
				if !ok1 || !ok2 {
					continue
				}
				if _, err := tx.Exec(ctx, `insert into exercise_alternatives (exercise_id, alternative_id)
					values ($1, $2) on conflict do nothing`, a, b); err != nil {
					return struct{}{}, err
				}
			}
		}
		mob, err := idsBySeedKey(ctx, tx, "mobility_exercises")
		if err != nil {
			return struct{}{}, err
		}
		for _, s := range domain.MobilitySeeds {
			if _, ok := mob[s.Key]; ok {
				continue
			}
			if _, err := tx.Exec(ctx, `insert into mobility_exercises (id, seed_key, name, zone, description, instructions,
				initial_dosage, common_errors, variants, level, source_reference)
				values ($1, $2, $3, $4, $5, $6, $7, $8, $9, $10, $11)`, newID(), s.Key, s.Name, s.Zone, s.Description,
				s.Instructions, s.InitialDosage, s.CommonErrors, s.Variants, s.Level, s.SourceReference); err != nil {
				return struct{}{}, err
			}
		}
		return struct{}{}, nil
	})
	return err
}

// idsBySeedKey maps seed keys to ids in "exercises" or "mobility_exercises".
func idsBySeedKey(ctx context.Context, db DB, table string) (map[string]string, error) {
	rows, err := db.Query(ctx, `select seed_key, id from `+table+` where seed_key is not null`)
	if err != nil {
		return nil, err
	}
	out := map[string]string{}
	var k, id string
	_, err = pgx.ForEachRow(rows, []any{&k, &id}, func() error { out[k] = id; return nil })
	return out, err
}

type exerciseDto struct {
	ID                      string   `json:"id"`
	Name                    string   `json:"name"`
	Category                string   `json:"category"`
	BodyRegion              string   `json:"bodyRegion"`
	PrimaryMuscles          []string `json:"primaryMuscles"`
	SecondaryMuscles        []string `json:"secondaryMuscles"`
	LoadType                string   `json:"loadType"`
	IsUnilateral            bool     `json:"isUnilateral"`
	AllowsOneRepMaxEstimate bool     `json:"allowsOneRepMaxEstimate"`
	Instructions            *string  `json:"instructions"`
}

type mobilityDto struct {
	ID              string  `json:"id"`
	Name            string  `json:"name"`
	Zone            string  `json:"zone"`
	Description     string  `json:"description"`
	Instructions    string  `json:"instructions"`
	InitialDosage   string  `json:"initialDosage"`
	CommonErrors    string  `json:"commonErrors"`
	Variants        string  `json:"variants"`
	Level           string  `json:"level"`
	SourceReference *string `json:"sourceReference"`
}

// Built-in entries plus the user's own, not archived, by name.
func (s *Server) listExercises(r *request) (any, error) {
	u, err := r.authed()
	if err != nil {
		return nil, err
	}
	rows, err := s.db.Query(r.Context(), `select id, name, category, body_region, primary_muscles, secondary_muscles,
		load_type, is_unilateral, allows_one_rep_max_estimate, instructions from exercises
		where archived_at is null and (owner_user_id is null or owner_user_id = $1) order by name`, u.ID)
	if err != nil {
		return nil, err
	}
	return pgx.CollectRows(rows, func(row pgx.CollectableRow) (exerciseDto, error) {
		var e exerciseDto
		err := row.Scan(&e.ID, &e.Name, &e.Category, &e.BodyRegion, &e.PrimaryMuscles, &e.SecondaryMuscles,
			&e.LoadType, &e.IsUnilateral, &e.AllowsOneRepMaxEstimate, &e.Instructions)
		return e, err
	})
}

// exerciseAlternatives are the seeded alternatives of a visible exercise, by name.
func (s *Server) exerciseAlternatives(r *request) (any, error) {
	u, err := r.authed()
	if err != nil {
		return nil, err
	}
	id, err := r.param("id")
	if err != nil {
		return nil, err
	}
	var visible bool
	if err := s.db.QueryRow(r.Context(), `select exists (select 1 from exercises where id = $1
		and (owner_user_id is null or owner_user_id = $2))`, id, u.ID).Scan(&visible); err != nil {
		return nil, err
	}
	if !visible {
		return nil, notFound("Exercise")
	}
	rows, err := s.db.Query(r.Context(), `select x.id, x.name, x.category, x.body_region, x.primary_muscles,
		x.secondary_muscles, x.load_type, x.is_unilateral, x.allows_one_rep_max_estimate, x.instructions
		from exercise_alternatives alt join exercises x on x.id = alt.alternative_id
		where alt.exercise_id = $1 and x.archived_at is null and (x.owner_user_id is null or x.owner_user_id = $2)
		order by x.name`, id, u.ID)
	if err != nil {
		return nil, err
	}
	return pgx.CollectRows(rows, func(row pgx.CollectableRow) (exerciseDto, error) {
		var e exerciseDto
		err := row.Scan(&e.ID, &e.Name, &e.Category, &e.BodyRegion, &e.PrimaryMuscles, &e.SecondaryMuscles,
			&e.LoadType, &e.IsUnilateral, &e.AllowsOneRepMaxEstimate, &e.Instructions)
		return e, err
	})
}

func (s *Server) listMobility(r *request) (any, error) {
	u, err := r.authed()
	if err != nil {
		return nil, err
	}
	rows, err := s.db.Query(r.Context(), `select id, name, zone, description, instructions, initial_dosage,
		common_errors, variants, level, source_reference from mobility_exercises
		where archived_at is null and (owner_user_id is null or owner_user_id = $1) order by name`, u.ID)
	if err != nil {
		return nil, err
	}
	return pgx.CollectRows(rows, func(row pgx.CollectableRow) (mobilityDto, error) {
		var m mobilityDto
		err := row.Scan(&m.ID, &m.Name, &m.Zone, &m.Description, &m.Instructions, &m.InitialDosage,
			&m.CommonErrors, &m.Variants, &m.Level, &m.SourceReference)
		return m, err
	})
}
