"""Shared canonical-JSON hash vectors for the app's sync client.

Written to ``mobile/test/fixtures/sync_vectors.json``; the Dart test checks
that ``payloadSha256`` produces the same hashes (see
``apps/learning/tests/test_sync_vectors.py``).
"""

from __future__ import annotations

from .services.canonical import canonical_json, payload_sha256

PAYLOADS = [
    {
        "session_id": "01935f4e-7c1a-7000-8000-000000000001",
        "mode": "topic",
        "source_id": "t1",
        "question_id": "6b1f8f0e-1111-4a3b-9c1d-000000000001",
        "revision_id": "6b1f8f0e-2222-4a3b-9c1d-000000000001",
        "topic_id": "6b1f8f0e-3333-4a3b-9c1d-000000000001",
        "selected_option_id": "",
        "pack_version": 2,
        "response_ms": 4200,
        "answered_at": "2026-12-15T10:00:00.000Z",
    },
    {
        "key": "learning.plan.B",
        "value": '{"start":20435,"exam":null,"minutes":20,"config":1}',
        "deleted": False,
        "updated_at": "2026-12-15T12:00:00.123Z",
    },
    {"z": 1, "a": {"y": [3, 2, 1], "b": True}, "m": None},
    {"text": "Yoʻl belgilari — Йўл белгилари — Дорожные знаки"},
    {"text": 'quote " backslash \\ slash / tab \t newline \n'},
    {"text": "emoji 🚗 and ʼ ʻ"},
    {"control": "\u0001\u001f"},
    {"empty": "", "zero": 0, "neg": -5, "big": 2147483647},
]


def build() -> list[dict]:
    return [
        {
            "payload": p,
            "canonical": canonical_json(p).decode(),
            "sha256": payload_sha256(p),
        }
        for p in PAYLOADS
    ]
