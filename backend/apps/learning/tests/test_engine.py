"""Unit tests for the Python reference learning engine (synthetic data only)."""

import pytest

from apps.learning import engine as e

CFG = e.LEARNING_CONFIG_V1
D = 20800


def att(q, correct, day, *, topic="t1", option=None, ms=5000):
    return e.Attempt(q, topic, correct, option or ("ok" if correct else "d1"), ms, day)


def test_mulberry32_known_values():
    # Same values as the original JavaScript mulberry32 for seed 1.
    r = e.Mulberry32(1)
    assert [int(r.next() * 4294967296) for _ in range(3)] == [
        2693262067,
        11749833,
        2265367787,
    ]


def test_fnv1a32_known_values():
    assert e.fnv1a32("") == 0x811C9DC5
    assert e.fnv1a32("a") == 0xE40C292C


@pytest.mark.parametrize(
    ("history", "expected"),
    [
        ([(True, 5000)], 5),
        ([(True, 15001)], 4),
        ([(False, 5000), (True, 5000)], 3),
        ([(False, 5000)], 1),
        ([(False, 5000), (False, 5000)], 0),
    ],
)
def test_quality_from_correctness_and_speed(history, expected):
    card = e.Card(q="q", topic="t1")
    *before, last = history
    for correct, _ in before:
        card.last_correct = correct
    a = att("q", last[0], D, ms=last[1])
    assert e.quality(card, a, CFG) == expected


def test_srs_intervals_follow_sm2():
    cards = e.srs_cards([att("q", True, D), att("q", True, D + 1), att("q", True, D + 7)], CFG)
    c = cards["q"]
    # 1 day, 6 days, then round(6 x 2.7) = 16 days (ease before the update).
    assert (c.reps, c.interval, c.ease, c.due) == (3, 16, 2800, D + 7 + 16)


def test_srs_wrong_answer_resets_and_lowers_ease():
    c = e.srs_cards([att("q", True, D), att("q", True, D + 1), att("q", False, D + 7)], CFG)["q"]
    assert (c.reps, c.interval, c.lapses, c.due) == (0, 1, 1, D + 8)
    assert c.ease == 2700 - 540  # q = 1


def test_srs_ease_never_below_minimum():
    attempts = [att("q", False, D + i) for i in range(10)]
    assert e.srs_cards(attempts, CFG)["q"].ease == CFG["srs"]["min_ease"]


def test_srs_early_correct_review_does_not_reschedule():
    c = e.srs_cards([att("q", True, D), att("q", True, D + 1), att("q", True, D + 2)], CFG)["q"]
    assert (c.reps, c.due, c.last_day) == (2, D + 7, D + 2)


def test_review_queue_order_and_cap():
    qs = [e.Question(f"q{i}", "t1" if i < 3 else "t2", 3) for i in range(6)]
    ts = [e.Topic("t1", 1.0), e.Topic("t2", 2.0)]
    attempts = [att(f"q{i}", False, D - i, topic=qs[i].topic) for i in range(6)]
    cards = e.srs_cards(attempts, CFG)
    queue = e.review_queue(cards, qs, ts, D, 15, CFG)
    # overdue x weight: q5 (5x2=10), q4 (4x2=8), q3 (6), q2 (3), q1 (2); q0 due tomorrow.
    assert queue == ["q5", "q4", "q3", "q2", "q1"]
    assert len(e.review_queue(cards, qs, ts, D, 1, CFG)) == 1  # 60 s / 36 s


def test_mastery_shrinks_toward_half_and_decays():
    qs = [e.Question("q1", "t1", 3)]
    ts = [e.Topic("t1", 1.0), e.Topic("t2", 1.0)]
    m = e.topic_mastery([att("q1", True, D)], qs, ts, D, CFG)
    assert m["t1"].mastery == pytest.approx((1 * 1 + 0.5 * 10) / 11)
    assert m["t1"].confidence == pytest.approx(1 / 11)
    assert m["t1"].coverage == 1.0
    assert m["t2"].mastery == 0.5 and m["t2"].n == 0
    # An old wrong answer weighs less than a fresh correct one.
    m = e.topic_mastery([att("q1", False, D - 28), att("q1", True, D)], qs, ts, D, CFG)
    raw = 1.0 / (1.0 + 0.25)
    assert m["t1"].mastery == pytest.approx((raw * 2 + 5) / 12, rel=1e-9)


def test_repeated_mistakes_rules():
    attempts = [
        att("a", False, D - 3),
        att("a", False, D - 1),  # wrong twice in window
        att("b", False, D - 100, option="d2"),
        att("b", False, D - 90, option="d2"),  # same distractor twice (old)
        att("c", False, D - 2),
        att("c", True, D - 1),  # once wrong only
        att("d", False, D - 5),
        att("d", False, D - 4),
        att("d", True, D - 2),
        att("d", True, D - 1),  # cleared by two correct in a row
    ]
    out = e.repeated_mistakes(attempts, D, CFG)
    assert out == [{"q": "a", "wrong": 2}, {"q": "b", "wrong": 0}]


def test_selection_is_deterministic_and_prefers_weak_topics():
    qs = [e.Question(f"{t}-{i}", t, 3) for t in ("weak", "strong") for i in range(10)]
    ts = [e.Topic("weak", 1.0), e.Topic("strong", 1.0)]
    attempts = [att(f"weak-{i}", False, D - 2, topic="weak") for i in range(5)]
    for day in (D - 3, D - 2):  # strong cards answered well and not due yet
        attempts += [att(f"strong-{i}", True, day, topic="strong") for i in range(5)]
    a = e.select_questions(qs, ts, attempts, D, 6, "s", CFG)
    b = e.select_questions(qs, ts, attempts, D, 6, "s", CFG)
    assert a == b
    assert all(x["topic"] == "weak" for x in a)
    only = e.select_questions(qs, ts, attempts, D, 50, "s", CFG, topic="strong")
    assert {x["topic"] for x in only} == {"strong"} and len(only) == 10


def test_placement_spreads_over_topics():
    qs = [e.Question(f"{t}-{i}", t, 1 + i % 5) for t in ("a", "b", "c") for i in range(5)]
    ts = [e.Topic("a", 1.0), e.Topic("b", 3.0), e.Topic("c", 2.0)]
    out = e.placement(qs, ts, 4, "x")
    assert [q.split("-")[0] for q in out] == ["b", "c", "a", "b"]
    assert all(int(q.split("-")[1]) % 5 == 2 for q in out[:3])  # difficulty 3 first


def test_readiness_thresholds_and_band():
    qs = [e.Question(f"q{i}", "t1", 3) for i in range(50)]
    ts = [e.Topic("t1", 1.0)]
    attempts = [att(f"q{i % 50}", i % 4 != 0, D - 1) for i in range(99)]
    exam = e.Exam(D - 1, 18, 18, 20)
    assert e.readiness(attempts, [exam], qs, ts, D, CFG)["state"] == "need_answers"
    attempts.append(att("q0", True, D))
    assert e.readiness(attempts, [], qs, ts, D, CFG)["state"] == "need_exam"
    r = e.readiness(attempts, [exam], qs, ts, D, CFG)
    assert r["state"] == "ok"
    assert r["sim_factor"] == 1.0 and r["coverage"] == 1.0
    assert r["low"] < r["value"] < r["high"]
    assert 0.0 <= r["value"] <= 1.0


def test_plan_has_reasons_mocks_and_final_exam():
    qs = [e.Question(f"{t}-{i}", t, 3) for t in ("a", "b", "c") for i in range(10)]
    ts = [e.Topic("a", 1.0), e.Topic("b", 1.0), e.Topic("c", 1.0)]
    attempts = [att(f"a-{i}", False, D - 2, topic="a") for i in range(4)]
    attempts += [att(f"a-{i}", False, D - 1, topic="a") for i in range(4)]
    attempts += [att(f"b-{i}", True, D - 1, topic="b") for i in range(8)]
    days = e.study_plan(qs, ts, attempts, D, D, D + 10, 15, 25, CFG)
    assert [d["day"] for d in days] == list(range(D, D + 10))  # ends the day before
    for d in days:
        assert d["tasks"], d
        for t in d["tasks"]:
            assert t["reason"] in {
                e.DUE_REVIEW,
                e.WEAK_TOPIC,
                e.REPEATED_MISTAKE,
                e.NOT_STARTED_TOPIC,
                e.MAINTAIN_TOPIC,
                e.EXAM_DATE_NEAR,
                e.MOCK_EXAM_DUE,
            }
    assert days[-1]["tasks"][-1]["kind"] in ("mock_exam", "topic")
    assert any(t["reason"] == e.EXAM_DATE_NEAR for t in days[-1]["tasks"])
    assert any(t["kind"] == "mock_exam" for t in days[3]["tasks"])  # every 4th day
    first_topic = next(t for t in days[0]["tasks"] if t["kind"] == "topic")
    assert first_topic["topic"] == "a" and first_topic["reason"] == e.WEAK_TOPIC


def test_plan_without_exam_is_fourteen_days_and_replans_missed_days():
    qs = [e.Question(f"a-{i}", "a", 3) for i in range(10)]
    ts = [e.Topic("a", 1.0)]
    full = e.study_plan(qs, ts, [], D, D, None, 15, 25, CFG)
    assert len(full) == 14 and full[0]["index"] == 0
    later = e.study_plan(qs, ts, [], D, D + 5, None, 15, 25, CFG)
    assert [d["index"] for d in later] == list(range(5, 14))
    assert e.study_plan(qs, ts, [], D, D + 20, None, 15, 25, CFG) == []
