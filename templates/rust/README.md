# Rust Template

Async Rust HTTP API with Axum, SQLx, PostgreSQL, and clean architecture.

## Stack

- **Rust 1.78+** - Language
- **Axum 0.7** - Web framework
- **SQLx 0.7** - Async SQL toolkit with compile-time checking
- **PostgreSQL 16** - Database
- **Tokio** - Async runtime
- **Tower** - Middleware ecosystem
- **Serde** - Serialization
- **Thiserror + Anyhow** - Error handling
- **Tracing** - Structured logging
- **Utoipa** - OpenAPI/Swagger generation
- **Validator** - Input validation
- **Cargo watch** - Hot reload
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
# Install Rust
curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh

# Install tools
cargo install cargo-watch sqlx-cli

# Start PostgreSQL (or use docker-compose up -d postgres)
# Set DATABASE_URL environment variable

# Run migrations
sqlx migrate run

# Start dev server with hot reload
cargo watch -x run
# or: cargo run
```

## Project Structure

```
src/
├── config/           # Configuration
├── errors/           # Error handling
├── handlers/         # HTTP handlers (Axum)
├── middleware/       # HTTP middleware
├── repositories/     # Data access (SQLx)
├── services/         # Business logic
├── main.rs           # Entry point
```

## Key Commands

```bash
# Development
cargo watch -x run          # Hot reload
cargo run                   # Run without hot reload

# Database
sqlx migrate run            # Run migrations
sqlx migrate add name       # Create new migration
sqlx prepare                # Prepare for offline builds

# Code Quality
cargo fmt                   # Format code
cargo clippy -- -D warnings # Lint
cargo check                 # Type check

# Testing
cargo test                  # Run all tests
cargo test -- --nocapture  # With output

# Building
cargo build --release       # Release build

# Docker
docker-compose up -d        # Start all services
docker-compose down         # Stop all services
docker build -t rust-template .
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

## Swagger UI

Not mounted by default. `utoipa` derive macros are on the request/response types
and handlers; see "OpenAPI" below for what is wired and what is not.

## OpenAPI

Auto-generated from handler annotations:

```rust
#[utoipa::path(
    get,
    path = "/api/v1/users/{id}",
    params(("id" = Uuid, Path)),
    responses((status = 200, body = UserResponse)),
    tag = "users"
)]
pub async fn get_user(...) { ... }
```

## Environment Variables

| Variable | Default | Description |
|----------|---------|-------------|
| ENV | development | Environment |
| PORT | 8080 | HTTP port |
| DATABASE_URL | postgres://user:pass@localhost:5432/db | PostgreSQL connection |
| JWT_SECRET | (required) | JWT signing secret |
| JWT_EXPIRATION | 24h | JWT token expiration |
| RUST_LOG | info | Log level |

## Clean Architecture Layers

1. **Handlers** - HTTP layer (Axum extractors, responses)
2. **Services** - Business logic, validation, orchestration
3. **Repositories** - Data access (SQLx queries)
4. **Config/Errors** - Shared utilities

Dependencies flow inward: Handler → Service → Repository

## SQLx: runtime-checked by default

The repository uses **runtime-checked** queries:

```rust
sqlx::query_as::<_, User>("SELECT id, email, name, created_at, updated_at FROM users WHERE id = $1")
    .bind(id)
    .fetch_optional(&self.pool)
    .await?
```

This compiles with no database present. The `query_as!` **macro** form checks
queries at *compile* time, but needs either `DATABASE_URL` during the build or a
committed `.sqlx/` cache from `cargo sqlx prepare` — so a fresh clone cannot
build until a database exists.

To switch to compile-time checking:

1. `cargo install sqlx-cli --no-default-features --features postgres`
2. Start PostgreSQL and export `DATABASE_URL`
3. Replace each `query_as::<_, T>(...)` with `query_as!(...)`
4. Run `cargo sqlx prepare` and commit the generated `.sqlx/` directory
5. Add `sqlx` feature `offline` (already present) so CI needs no database

## Validation happens in the service

`UserService::create_user` calls `input.validate()` — not the repository. If the
repository owned validation, any other implementation (a stub, a cache, a
different backend) would silently accept invalid input. The tests assert this by
injecting `StubUserRepository`.

## OpenAPI

`utoipa` derives are in place on the request/response types and handlers, but no
Swagger UI is mounted. To serve one, add `utoipa-swagger-ui` and wire it in
`create_router`. The `/health` and `/api/v1/users` routes are annotated but are
not yet collected into an `ApiDoc`.

## Windows note

Rust's MSVC toolchain needs Visual Studio Build Tools. If you are on the GNU
toolchain, the linker must live on a path **without spaces** — the default
`%USERPROFILE%` location breaks `ld.exe`.

## Testing

```bash
# Unit tests
cargo test

# Integration tests (require PostgreSQL)
cargo test --test integration_tests
```

## OpenAPI/Swagger

Auto-generated from handler annotations:

```rust
#[utoipa::path(
    get,
    path = "/api/v1/users/{id}",
    params(("id" = Uuid, Path)),
    responses((status = 200, body = UserResponse)),
    tag = "users"
)]
pub async fn get_user(...) { ... }
```

These annotations are not collected into an `ApiDoc` yet, so no schema is
served. Add `ApiDoc::openapi()` + `utoipa-swagger-ui` in `create_router` to
publish it.

## License

MIT