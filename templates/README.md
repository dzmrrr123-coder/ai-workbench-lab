# Project Templates

Ready-to-use project starters for common tech stacks.

## Available Templates

| Template | Stack | Category | Verified |
|----------|-------|----------|----------|
| [React](react/) | React + Vite + TS + Tailwind | Frontend | build, 3/3 tests, lint, rendered, Docker |
| [Vue](vue/) | Vue 3 + Vite + TS + Tailwind + Pinia | Frontend | build, 6/6 tests, lint, rendered, Docker |
| [Go](go/) | Go + Chi + SQLC + PostgreSQL | Backend | build, vet, gofmt, tests, Docker, live API |
| [Rust](rust/) | Rust + Axum + SQLx + PostgreSQL | Backend | build, 10/10 tests, clippy, fmt, Docker, live API |
| [Django](django/) | Django + DRF + Celery + Redis | Fullstack | check, 9/9 tests, ruff, black, Docker, migrations |

Per-template detail is in `TEMPLATE_REGISTRY.json` under `verified`.

**Coverage:** the three backend templates were run against a real PostgreSQL
(migrations applied, HTTP API exercised end to end). Celery/Redis in the Django
stack were **not** exercised — no broker was running.

## Quick Start

```bash
# 1. Choose a template
# 2. Copy to your project location
cp -r templates/react my-project

# 3. Navigate and setup
cd my-project

# 4. Install deps & start (see each template's README for details)
npm install && npm run dev
```

## Template Features

All templates include:
- **Modern tooling** (TypeScript, strict mode, latest versions)
- **Clean architecture** (separation of concerns)
- **Testing setup** (unit + integration)
- **Code quality** (linting, formatting, type checking)
- **Docker support** (multi-stage builds, docker-compose)
- **GitHub Actions CI** (lint, test, build, docker)
- **Hot reload** for development
- **OpenAPI/Swagger** ready (backend templates)

## Customization

Each template is a starting point. Customize:
- Package names / module paths
- Environment variables (`.env` files)
- Database models / API endpoints
- Styling (Tailwind config)
- CI/CD pipelines

## Adding New Templates

1. Create directory under `templates/<name>/`
2. Add `template.json` with metadata
3. Include full project structure
4. Update `TEMPLATE_REGISTRY.json`
5. Test the template works end-to-end