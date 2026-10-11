# Django Template

Modern Django REST API with PostgreSQL, Celery, Redis, and clean architecture.

## Stack

- **Django 5.x LTS** - Web framework
- **Django REST Framework 3.14+** - API toolkit
- **PostgreSQL 16** - Database
- **Celery + Redis** - Async task queue
- **Django-allauth** - Authentication
- **SimpleJWT** - JWT tokens
- **drf-spectacular** - OpenAPI/Swagger
- **Django-filter** - Filtering
- **Pytest** - Testing
- **Black + Ruff** - Formatting & linting
- **Docker** - Containerization

## Quick Start

### With Docker (Recommended)

```bash
# Start all services
docker-compose up -d

# Run migrations
docker-compose exec web python manage.py migrate

# Create superuser
docker-compose exec web python manage.py createsuperuser

# View logs
docker-compose logs -f web

# Stop
docker-compose down
```

### Local Development

```bash
# Create virtual environment
python -m venv venv
source venv/bin/activate  # Linux/Mac
# venv\Scripts\activate  # Windows

# Install dependencies (runtime + dev)
pip install -r requirements.txt -r requirements-dev.txt

# Set environment variables
cp .env.example .env
# Edit .env with your settings

# Start PostgreSQL & Redis (or use docker-compose up -d postgres redis)
# Set DATABASE_URL, REDIS_URL in .env

# Run migrations
python manage.py migrate

# Create superuser
python manage.py createsuperuser

# Start dev server
python manage.py runserver

# In another terminal: Start Celery worker
celery -A config worker -l info

# In another terminal: Start Celery beat
celery -A config beat -l info
```

## Project Structure

```
config/                 # Django settings & config
apps/
  users/                # Custom user model & auth
  core/                 # Shared utilities (exceptions, pagination, tasks)
  api/                  # API URL routing
tests/                  # Test suite
scripts/                # Utility scripts
```

## Key Commands

```bash
# Development
python manage.py runserver           # Start dev server
python manage.py shell_plus          # Enhanced shell

# Database
python manage.py migrate             # Run migrations
python manage.py makemigrations      # Create migrations
python manage.py showmigrations      # Show migration status

# Users
python manage.py createsuperuser     # Create admin user

# Celery
celery -A config worker -l info      # Start worker
celery -A config beat -l info        # Start scheduler
celery -A config flower              # Monitoring (if installed)

# Testing
pytest                              # Run tests
pytest --cov=apps                   # With coverage
pytest tests/ -v                    # Verbose

# Code Quality
ruff check .                        # Lint
ruff check --fix .                  # Auto-fix
black .                             # Format
black --check .                     # Check formatting

# Building
python manage.py collectstatic       # Collect static files
docker-compose build                # Build Docker images
```

## API Endpoints

| Method | Path | Description |
|--------|------|-------------|
| GET | /api/schema/ | OpenAPI schema |
| GET | /api/docs/ | Swagger UI |
| GET | /api/redoc/ | ReDoc |
| POST | /api/v1/auth/token/ | Get JWT tokens |
| POST | /api/v1/auth/token/refresh/ | Refresh token |
| GET | /api/v1/users/ | List users |
| POST | /api/v1/users/ | Create user |
| GET | /api/v1/users/me/ | Get current user |
| PUT/PATCH | /api/v1/users/update_me/ | Update current user |
| POST | /api/v1/users/change_password/ | Change password |

> The `me` endpoints are DRF `@action(detail=False)` routes on the users
> viewset, so they resolve to `/users/<action>/`, **not** `/users/me/<action>/`.

## Environment Variables

| Variable | Default | Description |
|----------|---------|-------------|
| DEBUG | False | Debug mode |
| SECRET_KEY | (required) | Django secret key |
| DATABASE_URL | postgres://user:pass@localhost:5432/db | PostgreSQL URL |
| REDIS_URL | redis://localhost:6379/0 | Redis URL |
| CELERY_BROKER_URL | redis://localhost:6379/1 | Celery broker |
| CELERY_RESULT_BACKEND | redis://localhost:6379/2 | Celery results |
| ALLOWED_HOSTS | localhost,127.0.0.1 | Allowed hosts |
| CORS_ALLOWED_ORIGINS | http://localhost:3000 | CORS origins |
| JWT_SIGNING_KEY | SECRET_KEY | JWT signing key |

## Custom User Model

Uses email as username field:

```python
# settings.py
AUTH_USER_MODEL = 'users.User'

# apps/users/models.py
class User(AbstractUser):
    username = None
    email = models.EmailField(unique=True)
    USERNAME_FIELD = 'email'
```

## Celery Tasks

```python
# apps/core/tasks.py
from celery import shared_task

@shared_task
def send_email_task(subject, message, recipient_list):
    send_mail(subject, message, from_email, recipient_list)

# Usage
send_email_task.delay('Subject', 'Message', ['user@example.com'])
```

## Testing

```bash
# All tests -- no PostgreSQL, Redis or Celery required
pytest

# With coverage
pytest --cov=apps --cov-report=html

# Verbose
pytest -v
```

Tests run against `config/settings_test.py` (wired in `pytest.ini`), which
overrides the production database with in-memory SQLite, makes password hashing
fast, and forces Celery tasks to run eagerly. That is why `pytest` works with no
services running.

`manage.py migrate` still needs a real PostgreSQL — the test override does not
apply to it.

### Test files

| File | Covers |
|---|---|
| `tests/conftest.py` | shared fixtures |
| `tests/test_users_api.py` | JWT issuance, permissions, password change |

## API Endpoints

DRF viewset actions resolve to `/users/<action>/`, not `/users/me/<action>`:

| Method | Path | Description |
|--------|------|-------------|
| GET | /api/v1/users/ | List users |
| POST | /api/v1/users/ | Create user |
| GET | /api/v1/users/me/ | Get current user |
| PATCH | /api/v1/users/update_me/ | Update current user |
| POST | /api/v1/users/change_password/ | Change password |

## OpenAPI/Swagger

Auto-generated at `/api/docs/` (Swagger UI) and `/api/redoc/`.

Customize in `config/settings.py`:

```python
SPECTACULAR_SETTINGS = {
    'TITLE': 'My API',
    'DESCRIPTION': 'API description',
    'VERSION': '1.0.0',
}
```

## Production Checklist

- [ ] Set `DEBUG=False`
- [ ] Use strong `SECRET_KEY`
- [ ] Configure `ALLOWED_HOSTS`
- [ ] Use PostgreSQL (not SQLite)
- [ ] Set up SSL/TLS
- [ ] Configure static files (WhiteNoise or CDN)
- [ ] Set up monitoring (Sentry, Datadog)
- [ ] Configure logging
- [ ] Run `collectstatic`
- [ ] Use Gunicorn with multiple workers

## License

MIT