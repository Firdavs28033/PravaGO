"""Shared golden vectors for the Dart and Python learning engines.

``build_vectors()`` is deterministic: synthetic learner profiles come from a
fixed-seed generator, and every expected output is produced by the Python
reference engine. The Dart test replays every case and must match exactly.
All ids here are synthetic test data.
"""

from __future__ import annotations

import json
import random
from typing import Any

from . import engine as e

CFG = e.LEARNING_CONFIG_V1
TODAY = 20800  # a fixed local day number (2026-12-12)


def _profile(rng: random.Random, n_topics: int, n_attempts: int, span: int) -> dict[str, Any]:
    topics = [
        {"id": f"t{i:02d}", "weight": rng.choice([0.5, 1.0, 1.0, 1.5, 2.0, 3.0])}
        for i in range(n_topics)
    ]
    questions = []
    for t in topics:
        for j in range(rng.randint(3, 12)):
            questions.append(
                {"id": f"{t['id']}-q{j:02d}", "topic": t["id"], "difficulty": rng.randint(1, 5)}
            )
    ability = {t["id"]: rng.choice([0.15, 0.35, 0.55, 0.75, 0.9]) for t in topics}
    days = sorted(rng.randint(TODAY - span, TODAY) for _ in range(n_attempts))
    attempts = []
    for day in days:
        q = rng.choice(questions)
        # A few attempts on questions that left the pack (stale history).
        qid = q["id"] if rng.random() > 0.03 else f"gone-{rng.randint(0, 3)}"
        correct = rng.random() < ability[q["topic"]]
        # Compact row: [question, topic, correct, option, response ms, day].
        attempts.append(
            [
                qid,
                q["topic"],
                1 if correct else 0,
                "ok" if correct else rng.choice(["d1", "d2", "d3"]),
                rng.choice([3000, 9000, 15000, 15001, 26000, 61000]),
                day,
            ]
        )
    exams = []
    for day in sorted(rng.randint(TODAY - span, TODAY) for _ in range(rng.randint(0, 5))):
        exams.append(
            {"day": day, "correct": rng.randint(8, 20), "min_correct": 18, "question_count": 20}
        )
    return {"topics": topics, "questions": questions, "attempts": attempts, "exams": exams}


def _parse(p: dict[str, Any]):
    return (
        [e.Question(**q) for q in p["questions"]],
        [e.Topic(**t) for t in p["topics"]],
        [e.Attempt(a[0], a[1], a[2] == 1, a[3], a[4], a[5]) for a in p["attempts"]],
        [e.Exam(**x) for x in p["exams"]],
    )


def expected(kind: str, inp: dict[str, Any]) -> Any:
    if kind == "rng":
        r = e.Mulberry32(e.fnv1a32(inp["seed"]))
        return {"seed": e.fnv1a32(inp["seed"]), "values": [r.next() for _ in range(8)]}
    qs, ts, ats, exs = _parse(inp["profile"])
    today = inp["today"]
    if kind == "srs":
        cards = e.srs_cards(ats, CFG)
        return [cards[k].to_json() for k in sorted(cards)]
    if kind == "queue":
        return e.review_queue(e.srs_cards(ats, CFG), qs, ts, today, inp["daily_minutes"], CFG)
    if kind == "mastery":
        m = e.topic_mastery(ats, qs, ts, today, CFG)
        return [m[t.id].to_json() for t in ts]
    if kind == "repeated":
        return e.repeated_mistakes(ats, today, CFG)
    if kind == "select":
        return e.select_questions(
            qs, ts, ats, today, inp["count"], inp["seed"], CFG, topic=inp.get("topic")
        )
    if kind == "placement":
        return e.placement(qs, ts, inp["count"], inp["seed"])
    if kind == "readiness":
        return e.readiness(ats, exs, qs, ts, today, CFG)
    if kind == "plan":
        before = [a for a in ats if a.day < today]  # state at the start of today
        return e.study_plan(
            qs,
            ts,
            before,
            inp["start_day"],
            today,
            inp.get("exam_day"),
            inp["daily_minutes"],
            inp["mock_minutes"],
            CFG,
        )
    raise ValueError(kind)


# (kind, number of cases)
PLAN = [
    ("rng", 10),
    ("srs", 40),
    ("queue", 25),
    ("mastery", 30),
    ("repeated", 25),
    ("select", 35),
    ("placement", 15),
    ("readiness", 30),
    ("plan", 40),
]


def build_vectors() -> dict[str, Any]:
    rng = random.Random(20261215)  # noqa: S311 - deterministic test data, not security
    cases = []
    for kind, n in PLAN:
        for i in range(n):
            if kind == "rng":
                inp: dict[str, Any] = {"seed": f"seed-{i}-ʻoʼ-ё"}
                cases.append(
                    {
                        "name": f"{kind}-{i:02d}",
                        "kind": kind,
                        "input": inp,
                        "expected": expected(kind, inp),
                    }
                )
                continue
            n_attempts = (
                rng.choice([0, 1, 5, 30, 80, 160])
                if kind != "readiness"
                else (rng.choice([20, 99, 100, 130, 200]))
            )
            span = rng.choice([0, 3, 14, 45, 120])
            inp = {
                "profile": _profile(rng, rng.randint(1, 8), n_attempts, span),
                "today": TODAY + rng.choice([0, 0, 1, 7]),
            }
            if kind in ("queue", "plan"):
                inp["daily_minutes"] = rng.choice([5, 15, 30, 45])
            if kind in ("select", "placement"):
                inp["count"] = rng.choice([1, 5, 8, 10, 20])
                inp["seed"] = f"{kind}-{i}"
            if kind == "select" and i % 3 == 0:
                inp["topic"] = inp["profile"]["topics"][0]["id"]
            if kind == "plan":
                inp["start_day"] = inp["today"] - rng.choice([0, 0, 2, 5, 13, 20])
                inp["mock_minutes"] = 25
                if i % 2 == 0:
                    inp["exam_day"] = inp["today"] + rng.choice([1, 3, 6, 10, 30])
            cases.append(
                {
                    "name": f"{kind}-{i:02d}",
                    "kind": kind,
                    "input": inp,
                    "expected": expected(kind, inp),
                }
            )
    return {"config": CFG, "today": TODAY, "cases": cases}


def dumps(v: dict[str, Any]) -> str:
    return json.dumps(v, ensure_ascii=False, separators=(",", ":"), sort_keys=True) + "\n"
