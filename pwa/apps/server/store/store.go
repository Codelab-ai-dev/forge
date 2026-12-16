// Package store connects to Postgres and applies the SQL migrations.
//
// Migrations live in migrations/ as NNNN_name.sql with an entry in
// migrations/meta/_journal.json. Statements are separated by
// "--> statement-breakpoint". Applied migrations are recorded in
// drizzle.__drizzle_migrations, the table the earlier drizzle-kit setup
// used, so existing databases keep working.
package store

import (
	"context"
	"crypto/rand"
	"crypto/sha256"
	"embed"
	"encoding/binary"
	"encoding/hex"
	"encoding/json"
	"fmt"
	"strings"
	"time"

	"github.com/jackc/pgx/v5"
	"github.com/jackc/pgx/v5/pgxpool"
)

//go:embed migrations/*.sql migrations/meta/_journal.json
var migrations embed.FS

type journal struct {
	Entries []struct {
		When int64  `json:"when"`
		Tag  string `json:"tag"`
	} `json:"entries"`
}

// Connect opens a pool and applies pending migrations.
func Connect(ctx context.Context, url string) (*pgxpool.Pool, error) {
	cfg, err := pgxpool.ParseConfig(url)
	if err != nil {
		return nil, err
	}
	if cfg.MaxConns > 10 {
		cfg.MaxConns = 10
	}
	pool, err := pgxpool.NewWithConfig(ctx, cfg)
	if err != nil {
		return nil, err
	}
	if err := Migrate(ctx, pool); err != nil {
		pool.Close()
		return nil, err
	}
	return pool, nil
}

// Migrate applies, in one transaction each, the migrations newer than the last applied one.
func Migrate(ctx context.Context, pool *pgxpool.Pool) error {
	raw, err := migrations.ReadFile("migrations/meta/_journal.json")
	if err != nil {
		return err
	}
	var j journal
	if err := json.Unmarshal(raw, &j); err != nil {
		return err
	}
	conn, err := pool.Acquire(ctx)
	if err != nil {
		return err
	}
	defer conn.Release()
	// Several instances starting together migrate one at a time.
	if _, err := conn.Exec(ctx, `select pg_advisory_lock(7253461)`); err != nil {
		return err
	}
	defer conn.Exec(context.WithoutCancel(ctx), `select pg_advisory_unlock(7253461)`)

	if _, err := conn.Exec(ctx, `create schema if not exists drizzle;
		create table if not exists drizzle.__drizzle_migrations (id serial primary key, hash text not null, created_at bigint)`); err != nil {
		return err
	}
	var last int64
	if err := conn.QueryRow(ctx, `select coalesce(max(created_at), 0) from drizzle.__drizzle_migrations`).Scan(&last); err != nil {
		return err
	}
	for _, e := range j.Entries {
		if e.When <= last {
			continue
		}
		sql, err := migrations.ReadFile("migrations/" + e.Tag + ".sql")
		if err != nil {
			return err
		}
		sum := sha256.Sum256(sql)
		err = pgx.BeginFunc(ctx, conn, func(tx pgx.Tx) error {
			for _, stmt := range strings.Split(string(sql), "--> statement-breakpoint") {
				if strings.TrimSpace(stmt) == "" {
					continue
				}
				if _, err := tx.Exec(ctx, stmt); err != nil {
					return err
				}
			}
			_, err := tx.Exec(ctx, `insert into drizzle.__drizzle_migrations (hash, created_at) values ($1, $2)`,
				hex.EncodeToString(sum[:]), e.When)
			return err
		})
		if err != nil {
			return fmt.Errorf("migration %s: %w", e.Tag, err)
		}
	}
	return nil
}

// NewID returns a UUIDv7 (time-ordered), like the ids the web app creates.
func NewID() string {
	var b [16]byte
	_, _ = rand.Read(b[:])
	binary.BigEndian.PutUint64(b[0:8], uint64(time.Now().UnixMilli())<<16|binary.BigEndian.Uint64(b[0:8])&0xffff)
	b[6] = b[6]&0x0f | 0x70
	b[8] = b[8]&0x3f | 0x80
	h := hex.EncodeToString(b[:])
	return h[0:8] + "-" + h[8:12] + "-" + h[12:16] + "-" + h[16:20] + "-" + h[20:32]
}
