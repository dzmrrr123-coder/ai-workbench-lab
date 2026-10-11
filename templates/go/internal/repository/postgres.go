package repository

import (
	"context"
	"time"

	"github.com/jackc/pgx/v5"
	"github.com/jackc/pgx/v5/pgxpool"
	"github.com/jackc/pgx/v5/stdlib"
	"github.com/pressly/goose/v3"
	"github.com/rs/zerolog/log"
	"github.com/yourorg/go-template/pkg/errors"
)

type PostgresDB struct {
	Pool *pgxpool.Pool
}

func NewPostgresDB(databaseURL string) (*PostgresDB, error) {
	config, err := pgxpool.ParseConfig(databaseURL)
	if err != nil {
		return nil, errors.Wrap(err, "DATABASE_CONFIG", "Failed to parse database config")
	}

	config.MaxConns = 25
	config.MinConns = 5
	config.MaxConnLifetime = time.Hour
	config.MaxConnIdleTime = 30 * time.Minute
	config.HealthCheckPeriod = time.Minute

	pool, err := pgxpool.NewWithConfig(context.Background(), config)
	if err != nil {
		return nil, errors.Wrap(err, "DATABASE_CONNECT", "Failed to create connection pool")
	}

	ctx, cancel := context.WithTimeout(context.Background(), 5*time.Second)
	defer cancel()

	if err := pool.Ping(ctx); err != nil {
		return nil, errors.Wrap(err, "DATABASE_PING", "Failed to ping database")
	}

	log.Info().Msg("Database connection established")
	return &PostgresDB{Pool: pool}, nil
}

func (db *PostgresDB) Close() {
	db.Pool.Close()
	log.Info().Msg("Database connection closed")
}

// RunMigrations bridges the pgx pool into database/sql, because goose speaks
// database/sql. The pool is handed over with stdlib.OpenDBFromPool -- do not
// also pass a connection string, or the two connections will disagree.
func RunMigrations(db *PostgresDB) error {
	sqlDB := stdlib.OpenDBFromPool(db.Pool)
	defer sqlDB.Close()

	goose.SetBaseFS(nil)

	if err := goose.SetDialect("postgres"); err != nil {
		return errors.Wrap(err, "MIGRATION_DIALECT", "Failed to set dialect")
	}

	if err := goose.Up(sqlDB, "migrations"); err != nil {
		return errors.Wrap(err, "MIGRATION_UP", "Failed to run migrations")
	}

	log.Info().Msg("Migrations completed successfully")
	return nil
}

// WithTransaction runs fn inside a transaction, rolling back on error or panic.
//
// It takes pgx.Tx, NOT *sql.Tx: pgxpool.Pool.Begin returns pgx.Tx and the two
// interfaces are not interchangeable, so a *sql.Tx signature cannot compile
// against this pool.
func (db *PostgresDB) WithTransaction(ctx context.Context, fn func(pgx.Tx) error) error {
	tx, err := db.Pool.Begin(ctx)
	if err != nil {
		return errors.Wrap(err, "TRANSACTION_START", "Failed to start transaction")
	}

	defer func() {
		if p := recover(); p != nil {
			_ = tx.Rollback(ctx)
			panic(p)
		}
	}()

	if err := fn(tx); err != nil {
		if rbErr := tx.Rollback(ctx); rbErr != nil {
			log.Error().Err(rbErr).Msg("Failed to rollback transaction")
		}
		return err
	}

	return tx.Commit(ctx)
}
