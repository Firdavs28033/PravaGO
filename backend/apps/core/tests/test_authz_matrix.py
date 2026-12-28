"""Authorization matrix: every API endpoint x every role (SECURITY §3, §14).

The expected-access table below must list every URL pattern under /api/v1/;
a new endpoint without an entry fails ``test_matrix_covers_every_endpoint``.
Roles: anonymous, guest, learner, learner pending deletion, staff (Django
Admin user without an app token: staff gets no API privileges).
"""

from __future__ import annotations

import uuid

import pytest
from django.urls import URLPattern, URLResolver, get_resolver
from rest_framework.test import APIClient
from rest_framework.views import APIView

from apps.accounts.models import User, UserStatus
from conftest import DEVICE, authed, tg_login

pytestmark = pytest.mark.django_db

ROLES = ["anonymous", "guest", "learner", "pending_deletion", "staff_session"]
PUBLIC = dict.fromkeys(ROLES, True)
GUEST_OR_LEARNER = {
    "anonymous": False,
    "guest": True,
    "learner": True,
    "pending_deletion": True,
    "staff_session": False,
}
LEARNER = {
    "anonymous": False,
    "guest": False,
    "learner": True,
    "pending_deletion": False,
    "staff_session": False,
}
LEARNER_ANY = {**LEARNER, "pending_deletion": True}

# (path, method) -> roles allowed past authentication/authorization.
MATRIX: dict[tuple[str, str], dict[str, bool]] = {
    ("health/live", "GET"): PUBLIC,
    ("health/ready", "GET"): PUBLIC,
    ("schema", "GET"): PUBLIC,  # mounted outside production only
    # Signed packs without personal data: offline guests have no token.
    ("content/packs/latest", "GET"): PUBLIC,
    ("content/packs/revocations", "GET"): PUBLIC,
    ("content/packs/<str:channel>/<int:pack_version>/file", "GET"): PUBLIC,
    ("auth/guest", "POST"): PUBLIC,
    ("auth/telegram/start", "POST"): PUBLIC,
    ("auth/telegram/complete", "POST"): PUBLIC,
    ("auth/token/refresh", "POST"): PUBLIC,
    ("auth/logout", "POST"): GUEST_OR_LEARNER,
    ("me", "GET"): LEARNER_ANY,
    ("me", "PATCH"): LEARNER_ANY,
    ("me/deletion/telegram", "POST"): LEARNER,
    ("me/deletion", "POST"): LEARNER_ANY,
    ("me/deletion", "DELETE"): LEARNER_ANY,
    ("me/export", "GET"): LEARNER_ANY,
    ("me/devices", "POST"): LEARNER,
    ("sync/events", "POST"): LEARNER,
    ("sync/state", "GET"): LEARNER,
    ("progress/summary", "GET"): LEARNER,
    ("arena/me", "GET"): LEARNER,
    ("arena/me/nickname", "POST"): LEARNER,
    ("arena/leaderboard", "GET"): LEARNER,
    ("arena/duels", "GET"): LEARNER,
    ("arena/duels", "POST"): LEARNER,
    ("arena/duels/<uuid:duel_id>", "GET"): LEARNER,
    ("arena/duels/<uuid:duel_id>/start", "POST"): LEARNER,
    ("arena/duels/<uuid:duel_id>/answers", "POST"): LEARNER,
    ("arena/duels/<uuid:duel_id>/resign", "POST"): LEARNER,
}


def _api_routes():
    """(path, view_class) for every URL under /api/v1/."""
    out = []

    def walk(patterns, prefix):
        for p in patterns:
            if isinstance(p, URLResolver):
                walk(p.url_patterns, prefix + str(p.pattern))
            elif isinstance(p, URLPattern):
                full = prefix + str(p.pattern)
                if full.startswith("api/v1/"):
                    out.append((full.removeprefix("api/v1/"), p.callback.cls))

    walk(get_resolver().url_patterns, "")
    return out


def _methods(view_cls) -> set[str]:
    return {
        m.upper()
        for m in view_cls.http_method_names
        if hasattr(view_cls, m) and m not in ("options", "head")
    }


def test_matrix_covers_every_endpoint():
    declared = set(MATRIX)
    actual = {(path, m) for path, cls in _api_routes() for m in _methods(cls)}
    assert actual == declared


def test_every_api_view_declares_permissions_explicitly():
    for path, cls in _api_routes():
        assert issubclass(cls, APIView), path
        if path == "schema":
            continue  # third-party view; public by design outside production
        own = any("permission_classes" in vars(k) for k in cls.__mro__ if k is not APIView)
        assert own, f"{path}: relies on the default permission classes"
        own = any("authentication_classes" in vars(k) for k in cls.__mro__ if k is not APIView)
        assert own, f"{path}: relies on the default authentication classes"


@pytest.fixture
def clients(db):
    anon = APIClient()
    g = APIClient().post("/api/v1/auth/guest", {"device": DEVICE}, format="json").json()
    learner = tg_login(APIClient(), "+998901000100")
    pending = tg_login(APIClient(), "+998901000200")
    User.objects.filter(phone_e164="+998901000200").update(status=UserStatus.PENDING_DELETION)
    staff = User.objects.create_superuser("matrix-admin", password=None)
    staff_client = APIClient()
    staff_client.force_login(staff)  # Django session cookie, no bearer token
    from django.core.cache import cache

    cache.clear()
    return {
        "anonymous": anon,
        "guest": authed(g),
        "learner": authed(learner),
        "pending_deletion": authed(pending),
        "staff_session": staff_client,
    }


# A minimal (often invalid) body: we only check the auth layer's verdict.
BODIES = {"me": {"display_name": "x"}}


@pytest.mark.parametrize("role", ROLES)
def test_authz_matrix(clients, role):
    failures = []
    # State-changing calls last: cancelling deletion re-activates the account
    # and logout revokes the device the other calls authenticate with.
    last = {("me/deletion", "DELETE"): 1, ("auth/logout", "POST"): 2}
    items = sorted(MATRIX.items(), key=lambda kv: last.get(kv[0], 0))
    for (path, method), access in items:
        allowed = access[role]
        client = clients[role]
        kwargs = {"format": "json"}
        if method in ("POST", "PATCH"):
            kwargs["data"] = BODIES.get(path, {})
        if path == "sync/events":
            kwargs["HTTP_IDEMPOTENCY_KEY"] = uuid.uuid4().hex
        url = path.replace("<str:channel>", "dev").replace("<int:pack_version>", "1")
        url = url.replace("<uuid:duel_id>", str(uuid.uuid4()))
        resp = getattr(client, method.lower())(f"/api/v1/{url}", **kwargs)
        denied = resp.status_code in (401, 403)
        if allowed and denied:
            failures.append(f"{method} {path}: {role} wrongly denied ({resp.status_code})")
        if not allowed and not denied:
            failures.append(f"{method} {path}: {role} wrongly allowed ({resp.status_code})")
        if not allowed and role == "anonymous" and resp.status_code != 401:
            failures.append(f"{method} {path}: anonymous should get 401")
    assert not failures, "\n".join(failures)
