# Go Template

Clean architecture Go HTTP API with Chi router, SQLC, PostgreSQL, and Docker.

## Stack

- **Go 1.22** - Language
- **Chi v5** - Lightweight router
- **SQLC** - Type-safe SQL code generation
- **PostgreSQL 16** - Database
- **pgx/v5** - PostgreSQL driver
- **Goose** - Database migrations
- **Zerolog** - Structured logging
- **Wire** - Dependency injection (optional)
- **Air** - Hot reload for development
- **Docker** - Containerization

## Quick Start

### With Docker (Recommended)

```bash
# Start all services
docker-compose up -d

# View logs
docker-compose logs -f app

# Stop
docker-compose down
```

### Local Development

```bash
# Install dependencies
go mod download

# Install tools
go install github.com/cosmtrek/air@latest
go install github.com/sqlc-dev/sqlc/cmd/sqlc@latest
go install github.com/pressly/goose/v3/cmd/goose@latest

# Start PostgreSQL (or use docker-compose up -d postgres)
# Set DATABASE_URL environment variable

# Run migrations
goose -dir migrations postgres "$DATABASE_URL" up

# Generate SQLC code
sqlc generate

# Start dev server with hot reload
air
# or: go run ./cmd/server
```

## Project Structure

```
cmd/
  server/           # Application entry point
internal/
  handler/          # HTTP handlers
  service/          # Business logic
  repository/       # Data access
  middleware/       # HTTP middleware
pkg/
  config/           # Configuration
  errors/           # Error handling
migrations/         # SQL migrations (Goose)
sqlc/
  queries/          # SQLC query definitions
  sqlc.yaml         # SQLC config
docs/               # OpenAPI/Swagger docs
```

## Key Commands

```bash
# Development
air                          # Hot reload
go run ./cmd/server          # Run without hot reload

# Database
goose -dir migrations postgres "$DATABASE_URL" up      # Run migrations
goose -dir migrations postgres "$DATABASE_URL" down    # Rollback last migration
goose -dir migrations create add_users_table sql       # Create new migration

# Code Generation
sqlc generate              # Generate type-safe SQL code

# Testing
go test -v ./...           # Run all tests
go test -coverprofile=coverage.out ./... && go tool cover -html=coverage.out

# Building
go build -o bin/server ./cmd/server

# Docker
docker-compose up -d       # Start all services
docker-compose down        # Stop all services
docker build -t go-template .
```

## API Endpoints

| Method | Path | Description |
|--------|------|-------------|
| GET | /health | Health check |
| GET | /api/v1/users | List users |
| POST | /api/v1/users | Create user |
| GET | /api/v1/users/{id} | Get user |
| PUT | /api/v1/users/{id} | Update user |
| DELETE | /api/v1/users/{id} | Delete user |

## Environment Variables

| Variable | Default | Description |
|----------|---------|-------------|
| ENV | development | Environment (development/production) |
| PORT | 8080 | HTTP port |
| DATABASE_URL | postgres://user:pass@localhost:5432/db?sslmode=disable | PostgreSQL connection string |
| JWT_SECRET | (required) | JWT signing secret |
| JWT_EXPIRATION | 24h | JWT token expiration |

## Clean Architecture Layers

1. **Handler** - HTTP layer, request/response handling
2. **Service** - Business logic, validation, orchestration
3. **Repository** - Data access, SQL queries
4. **Pkg** - Shared utilities (config, errors)

Dependencies flow inward: Handler → Service → Repository

## SQLC Usage

Define queries in `sqlc/queries/*.sql`:

```sql
-- name: GetUser :one
SELECT * FROM users WHERE id = $1;
```

Run `sqlc generate` to create type-safe Go code in `internal/repository/sqlc/`.

## Testing

```bash
# All tests -- no database required
go test ./...

# Verbose
go test -v ./...

# Coverage
go test -coverprofile=coverage.out ./... && go tool cover -html=coverage.out
```

The service layer is tested against an in-memory `stubRepo` implementing
`repository.UserRepository`, so no PostgreSQL is needed. Repository tests would
require a live database and are not included.

## Dependency versions

`go.mod` is kept minimal and `go.sum` is committed, so builds are reproducible.
After changing imports run:

```bash
go mod tidy
```

and commit both files. Note that `github.com/jackc/pgx/v5/stdlib` is a separate
module on its own v1 version line — it does not take a v5 tag.

## License

MIT