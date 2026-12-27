"""The committed OpenAPI document matches the code (API_SPECIFICATION §1)."""

from pathlib import Path

import pytest
import yaml
from django.core.management import call_command

SCHEMA = Path(__file__).resolve().parents[3] / "openapi" / "schema.yaml"


def test_committed_schema_is_current(tmp_path):
    out = tmp_path / "schema.yaml"
    call_command("spectacular", "--file", str(out), "--validate", "--fail-on-warn")
    assert yaml.safe_load(out.read_text()) == yaml.safe_load(SCHEMA.read_text()), (
        "openapi/schema.yaml is stale: run "
        "`python manage.py spectacular --file openapi/schema.yaml --validate --fail-on-warn`"
    )


@pytest.mark.django_db
def test_schema_endpoint_serves_openapi_31(client):
    r = client.get("/api/v1/schema", HTTP_ACCEPT="application/vnd.oai.openapi+json")
    assert r.status_code == 200
    assert r.json()["openapi"].startswith("3.1")


def test_every_learner_endpoint_declares_bearer_auth():
    doc = yaml.safe_load(SCHEMA.read_text())
    public = {
        "/api/v1/content/packs/latest",
        "/api/v1/content/packs/revocations",
        "/api/v1/content/packs/{channel}/{pack_version}/file",
        "/api/v1/health/live",
        "/api/v1/health/ready",
        "/api/v1/auth/guest",
        "/api/v1/auth/telegram/start",
        "/api/v1/auth/telegram/complete",
        "/api/v1/auth/token/refresh",
    }
    for path, ops in doc["paths"].items():
        for method, op in ops.items():
            sec = op.get("security", [])
            if path in public:
                assert {"bearerAuth": []} not in sec, (path, method)
            else:
                assert sec == [{"bearerAuth": []}], (path, method)
