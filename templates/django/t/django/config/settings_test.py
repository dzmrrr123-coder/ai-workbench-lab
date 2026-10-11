"""Test settings: import production settings, then remove the external
dependencies so `pytest` runs with no PostgreSQL, Redis or Celery broker.

CI sets DATABASE_URL to a real PostgreSQL service and can still use this
module -- the override below is unconditional, which keeps the suite
hermetic and fast in every environment.
"""

from config.settings import *  # noqa: F401,F403

DEBUG = False

DATABASES = {
    "default": {
        "ENGINE": "django.db.backends.sqlite3",
        "NAME": ":memory:",
    }
}

# Fast, deterministic password hashing -- scrypt is far too slow per user.
PASSWORD_HASHERS = ["django.contrib.auth.hashers.MD5PasswordHasher"]

# Celery tasks must never reach a broker from a test.
CELERY_TASK_ALWAYS_EAGER = True
CELERY_TASK_EAGER_PROPAGATES = True

# Passwords are not emailed during tests.
EMAIL_BACKEND = "django.core.mail.backends.locmem.EmailBackend"

# Keep hashing fast for the allauth adapter.
ACCOUNT_EMAIL_VERIFICATION = "optional"
