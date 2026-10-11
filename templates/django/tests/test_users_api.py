"""Smoke tests for the users app.

These exist to prove the wiring: custom user model, JWT issuance, the
permissions on the viewset, and the "non-staff sees only itself" rule.
"""

import pytest
from django.contrib.auth import get_user_model
from rest_framework.test import APIClient

User = get_user_model()


@pytest.fixture
def api():
    return APIClient()


@pytest.fixture
def user(db):
    return User.objects.create_user(
        email="user@example.com", password="Str0ngPass!", first_name="Ada"
    )


@pytest.fixture
def other_user(db):
    return User.objects.create_user(email="other@example.com", password="Str0ngPass!")


@pytest.fixture
def staff(db):
    return User.objects.create_user(
        email="staff@example.com", password="Str0ngPass!", is_staff=True
    )


def test_custom_user_model_is_email_based(db):
    u = User.objects.create_user(email="x@example.com", password="Str0ngPass!")
    assert u.get_username() == "x@example.com"
    assert not hasattr(u, "username") or u.username in ("", None)


def test_me_requires_authentication(api):
    assert api.get("/api/v1/users/me/").status_code == 401


def test_me_returns_current_user(api, user):
    api.force_authenticate(user)
    res = api.get("/api/v1/users/me/")
    assert res.status_code == 200
    assert res.data["email"] == "user@example.com"
    assert res.data["full_name"] == "Ada"


def test_token_obtain_returns_access_and_refresh(api, user):
    res = api.post(
        "/api/v1/auth/token/",
        {"email": "user@example.com", "password": "Str0ngPass!"},
        format="json",
    )
    assert res.status_code == 200, res.data
    assert "access" in res.data
    assert "refresh" in res.data


def test_token_obtain_rejects_bad_password(api, user):
    res = api.post(
        "/api/v1/auth/token/",
        {"email": "user@example.com", "password": "wrong"},
        format="json",
    )
    assert res.status_code == 401


def test_non_staff_only_sees_self(api, user, other_user):
    api.force_authenticate(user)
    res = api.get("/api/v1/users/")
    assert res.status_code == 200
    emails = {row["email"] for row in res.data["results"]}
    assert emails == {"user@example.com"}


def test_staff_sees_everyone(api, staff, user, other_user):
    api.force_authenticate(staff)
    res = api.get("/api/v1/users/")
    assert res.status_code == 200
    emails = {row["email"] for row in res.data["results"]}
    assert {"staff@example.com", "user@example.com", "other@example.com"} <= emails


def test_change_password_requires_current_password(api, user):
    api.force_authenticate(user)
    res = api.post(
        "/api/v1/users/change_password/",
        {
            "old_password": "wrong",
            "new_password": "N3wStr0ng!",
            "new_password_confirm": "N3wStr0ng!",
        },
        format="json",
    )
    assert res.status_code == 400


def test_change_password_succeeds_and_applies(api, user):
    api.force_authenticate(user)
    res = api.post(
        "/api/v1/users/change_password/",
        {
            "old_password": "Str0ngPass!",
            "new_password": "N3wStr0ng!",
            "new_password_confirm": "N3wStr0ng!",
        },
        format="json",
    )
    assert res.status_code == 200, res.data
    user.refresh_from_db()
    assert user.check_password("N3wStr0ng!")
