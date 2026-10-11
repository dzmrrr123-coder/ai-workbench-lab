# Build stage.
#
# Use the rust:1 tag (latest stable 1.x), NOT a pinned old release: the
# committed Cargo.lock resolves dependencies that require edition2024, which
# any Cargo before 1.85 will refuse to parse.
FROM rust:1-bookworm AS builder

WORKDIR /app

RUN apt-get update && apt-get install -y --no-install-recommends \
    pkg-config \
    libssl-dev \
    postgresql-client \
    && rm -rf /var/lib/apt/lists/*

# --- dependency cache layer -------------------------------------------------
# Build a stub first so the dependency graph compiles while the build context
# is still small.
COPY Cargo.toml Cargo.lock ./
RUN mkdir src && echo "fn main() {}" > src/main.rs
RUN cargo build --release
RUN rm -rf src

# --- real source ------------------------------------------------------------
COPY src ./src
COPY migrations ./migrations

# cargo decides whether to rebuild from file mtimes. `COPY` can preserve host
# mtimes that look older than the stub build, so cargo skips the rebuild and
# the stub binary ships -- an image that starts and exits 0 doing nothing.
# touch forces the real source to be compiled.
RUN touch src/main.rs
RUN cargo build --release

# --- final stage ------------------------------------------------------------
FROM debian:bookworm-slim

RUN apt-get update && apt-get install -y --no-install-recommends \
    ca-certificates \
    libssl3 \
    postgresql-client \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /app

# The binary is named "server" because Cargo.toml declares [[bin]] name =
# "server"; the package is rust-template.
COPY --from=builder /app/target/release/server /app/server
COPY --from=builder /app/migrations /app/migrations

EXPOSE 8080

CMD ["./server"]