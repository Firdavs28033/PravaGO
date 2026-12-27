"""Shared builders for content tests. All content here is [SYNTHETIC] test data."""

import copy
import hashlib
from datetime import UTC, datetime, timedelta

import pytest
from django.contrib.auth import get_user_model

from apps.content.models import SigningKey
from apps.content.services import importer, signing

SVG = b'<svg xmlns="http://www.w3.org/2000/svg" width="10" height="10"><rect width="10" height="10"/></svg>'  # noqa: E501
NOW = datetime(2026, 12, 15, 12, 0, tzinfo=UTC)


def _q(code: str, n: int, *, synthetic: bool = True, media: bool = True) -> dict:
    m = "[SYNTHETIC] " if synthetic else ""
    return {
        "code": code,
        "topic": "t-signs",
        "difficulty": 2,
        "rule_refs": [{"document": "SYN-RULES", "version": "dev-1", "clause": "1.1"}],
        "media": ["img-1"] if media else [],
        "translations": {
            "uz_latn": {
                "stem": f"{m}Test savoli raqam {n}: qaysi javob toʻgʻri?",
                "explanation": "Sintetik izoh.",
                "status": "human_reviewed",
            },
            "uz_cyrl": {
                "stem": f"{m}Тест саволи рақам {n}: қайси жавоб тўғри?",
                "explanation": "Синтетик изоҳ.",
                "status": "human_reviewed",
            },
            "ru": {
                "stem": f"{m}Тестовый вопрос номер {n}: какой ответ верный?",
                "explanation": "Синтетическое пояснение.",
                "status": "human_reviewed",
            },
        },
        "options": [
            {"correct": True, "text": {"uz_latn": "Ha", "uz_cyrl": "Ҳа", "ru": "Да"}},
            {
                "correct": False,
                "text": {"uz_latn": "Yoʻq", "uz_cyrl": "Йўқ", "ru": "Нет"},
                "why_incorrect": {
                    "uz_latn": "Sababi bor.",
                    "uz_cyrl": "Сабаби бор.",
                    "ru": "Есть причина.",
                },
            },
        ],
    }


def make_payload(*, kind: str = "synthetic", n_questions: int = 2) -> dict:
    synthetic = kind == "synthetic"
    marker = "[SYNTHETIC] " if synthetic else ""
    return copy.deepcopy(
        {
            "format": importer.FORMAT,
            "licenses": [
                {"code": "TEST-OK", "allows_commercial_use": True, "allows_modification": True},
                {"code": "TEST-NC", "allows_commercial_use": False},
                {
                    "code": "TEST-EXPIRED",
                    "allows_commercial_use": True,
                    "valid_until": "2020-01-01",
                },
            ],
            "categories": [{"slug": "b", "name": {"uz_latn": "B", "uz_cyrl": "B", "ru": "B"}}],
            "topics": [
                {
                    "slug": "t-signs",
                    "category": "b",
                    "name": {"uz_latn": "Belgilar", "uz_cyrl": "Белгилар", "ru": "Знаки"},
                }
            ],
            "rule_documents": [
                {
                    "code": "SYN-RULES",
                    "title": "[SYNTHETIC] rules",
                    "versions": [
                        {
                            "label": "dev-1",
                            "effective_from": "2026-01-01",
                            "status": "active",
                            "clauses": [{"ref": "1.1", "lang": "uz_latn", "text": "Qoida."}],
                        },
                        {
                            "label": "old-0",
                            "effective_from": "2020-01-01",
                            "status": "superseded",
                            "clauses": [{"ref": "1.1", "lang": "uz_latn", "text": "Eski."}],
                        },
                    ],
                }
            ],
            "source": {"kind": kind, "name": f"Test source {kind}", "license": "TEST-OK"},
            "media": [
                {
                    "key": "img-1",
                    "kind": "svg",
                    "file": "img-1.svg",
                    "sha256": hashlib.sha256(SVG).hexdigest(),
                    "license": "TEST-OK",
                    "alt": {"uz_latn": "Rasm", "uz_cyrl": "Расм", "ru": "Картинка"},
                }
            ],
            "questions": [
                _q(f"Q-{i:03d}", i, synthetic=synthetic) for i in range(1, n_questions + 1)
            ],
            "signs": [
                {
                    "code": "S-1",
                    "group": "warning",
                    "name": {
                        "uz_latn": f"{marker}Belgi",
                        "uz_cyrl": f"{marker}Белги",
                        "ru": f"{marker}Знак",
                    },
                    "description": {"uz_latn": "Tavsif.", "uz_cyrl": "Тавсиф.", "ru": "Описание."},
                    "media": "img-1",
                }
            ],
            "tickets": [
                {
                    "code": "T-1",
                    "name": {"uz_latn": "Bilet 1", "uz_cyrl": "Билет 1", "ru": "Билет 1"},
                    "kind": "custom_set",
                    "category": "B",
                    "questions": [f"Q-{i:03d}" for i in range(1, n_questions + 1)],
                }
            ],
        }
    )


@pytest.fixture
def media_root(tmp_path):
    root = tmp_path / "media"
    root.mkdir()
    (root / "img-1.svg").write_bytes(SVG)
    return root


@pytest.fixture
def users(db):
    User = get_user_model()
    return (
        User.objects.create_user("author"),
        User.objects.create_user("reviewer"),
    )


@pytest.fixture
def run_import(db, media_root):
    def _run(payload, *, publish=False, drafts=False):
        author, reviewer = importer.system_users()
        return importer.import_data(
            payload,
            author=author,
            reviewer=reviewer,
            media_root=media_root,
            publish_synthetic=publish,
            today=NOW.date(),
            drafts=drafts,
        )

    return _run


@pytest.fixture
def keys(db):
    """A dev root key + registered active pack-signing key (in memory only)."""
    root = signing.generate_key()
    pk = signing.generate_key()
    cert = signing.make_key_certificate(
        root,
        root_key_id="root-test",
        key_id="cpk-test",
        public_key=signing.public_b64(pk),
        valid_from=NOW - timedelta(days=1),
        valid_until=NOW + timedelta(days=365),
    )
    SigningKey.objects.create(
        key_id="cpk-test",
        public_key=signing.public_b64(pk),
        key_certificate=cert,
        status=SigningKey.Status.ACTIVE,
        valid_from=NOW - timedelta(days=1),
        valid_until=NOW + timedelta(days=365),
    )
    return {"root": root, "roots": {"root-test": signing.public_b64(root)}, "pack": pk}
