"""The committed mobile golden vectors match the Python reference engine."""

import json
from collections import Counter
from pathlib import Path

from apps.learning.vectors import build_vectors, dumps, expected

VECTORS = Path(__file__).resolve().parents[4] / "mobile/test/fixtures/learning_vectors.json"


def test_committed_vectors_are_up_to_date():
    assert VECTORS.read_text(encoding="utf-8") == dumps(build_vectors()), (
        "run: python manage.py make_learning_vectors "
        "--out ../mobile/test/fixtures/learning_vectors.json"
    )


def test_vectors_cover_every_component_with_at_least_200_cases():
    data = json.loads(VECTORS.read_text(encoding="utf-8"))
    kinds = Counter(c["kind"] for c in data["cases"])
    assert sum(kinds.values()) >= 200
    assert set(kinds) == {
        "rng",
        "srs",
        "queue",
        "mastery",
        "repeated",
        "select",
        "placement",
        "readiness",
        "plan",
    }
    states = Counter(c["expected"]["state"] for c in data["cases"] if c["kind"] == "readiness")
    assert set(states) == {"need_answers", "need_exam", "ok"}


def test_every_case_replays_identically():
    data = json.loads(VECTORS.read_text(encoding="utf-8"))
    for case in data["cases"]:
        assert expected(case["kind"], case["input"]) == case["expected"], case["name"]
