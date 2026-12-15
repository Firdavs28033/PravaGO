"""PravaGO Smart Learning Engine — Python reference implementation (Phase 4).

Pure, deterministic functions over plain data (docs/SMART_LEARNING_ENGINE.md).
The Dart engine in ``mobile/lib/features/learning/domain/learning_engine.dart``
mirrors this module line by line; both are checked against the shared golden
vectors in ``mobile/test/fixtures/learning_vectors.json``.

Determinism rules (so that Dart and Python agree bit for bit):
- days are integers (local calendar days since 1970-01-01), never timestamps;
- no transcendental functions: decay is repeated multiplication by a constant;
- float expressions are evaluated in the same order in both languages;
- SRS ease is kept in integer thousandths;
- randomness comes from a seeded mulberry32 generator, seeded by FNV-1a.
"""

from __future__ import annotations

from dataclasses import dataclass, field
from typing import Any

# ---------------------------------------------------------------------------
# Configuration
# ---------------------------------------------------------------------------

LEARNING_CONFIG_V1: dict[str, Any] = {
    "version": 1,
    "srs": {
        "start_ease": 2500,  # thousandths
        "min_ease": 1300,
        "fast_ms": 15000,
        "first_interval": 1,
        "second_interval": 6,
        "seconds_per_card": 36,
    },
    "mastery": {
        "k": 10,
        # 2 ** (-1 / 14): half-life of 14 days, applied once per day of age.
        "decay_per_day": 0.9516951530106196,
        "difficulty_weights": [0.6, 0.8, 1.0, 1.2, 1.4],
        "weak_threshold": 0.7,
    },
    "repeated": {"window_days": 30, "min_wrong": 2, "clear_streak": 2},
    "selection": {
        "alpha": 1.0,
        "beta": 0.8,
        "gamma": 1.0,
        "delta": 0.6,
        "epsilon": 0.3,
        "zeta": 0.7,
        "jitter": 0.05,
        "recent_days": 1,
    },
    "readiness": {
        "min_answers": 100,
        "min_exams": 1,
        "exams_window": 3,
        "k": 200,
        "coverage_floor": 0.6,
        "sim_min": 0.6,
        "sim_max": 1.1,
        "band": 0.25,
    },
    "plan": {
        "days": 14,
        "task_questions": 10,
        "seconds_per_question": 36,
        "max_topic_tasks": 3,
        "mock_every": 4,
        "mistakes_every": 2,
        "mistakes_max": 10,
        "new_topic_need": 0.45,
        "repeated_bonus": 0.25,
    },
}

# Reason codes (rendered by the app as localized sentences with parameters).
DUE_REVIEW = "DUE_REVIEW"
WEAK_TOPIC = "WEAK_TOPIC"
REPEATED_MISTAKE = "REPEATED_MISTAKE"
NOT_STARTED_TOPIC = "NOT_STARTED_TOPIC"
NEW_QUESTION = "NEW_QUESTION"
MAINTAIN_TOPIC = "MAINTAIN_TOPIC"
EXAM_DATE_NEAR = "EXAM_DATE_NEAR"
MOCK_EXAM_DUE = "MOCK_EXAM_DUE"

# ---------------------------------------------------------------------------
# Inputs
# ---------------------------------------------------------------------------


@dataclass(frozen=True)
class Question:
    id: str
    topic: str
    difficulty: int


@dataclass(frozen=True)
class Topic:
    id: str
    weight: float


@dataclass(frozen=True)
class Attempt:
    q: str
    topic: str
    correct: bool
    option: str
    ms: int
    day: int


@dataclass(frozen=True)
class Exam:
    day: int
    correct: int
    min_correct: int
    question_count: int


# ---------------------------------------------------------------------------
# Seeded randomness
# ---------------------------------------------------------------------------

_M32 = 0xFFFFFFFF


def fnv1a32(text: str) -> int:
    h = 0x811C9DC5
    for b in text.encode("utf-8"):
        h ^= b
        h = (h * 0x01000193) & _M32
    return h


class Mulberry32:
    def __init__(self, seed: int) -> None:
        self._a = seed & _M32

    def next(self) -> float:
        self._a = (self._a + 0x6D2B79F5) & _M32
        t = self._a
        t = ((t ^ (t >> 15)) * (t | 1)) & _M32
        t = (t ^ ((t + (((t ^ (t >> 7)) * (t | 61)) & _M32)) & _M32)) & _M32
        return ((t ^ (t >> 14)) & _M32) / 4294967296.0


# ---------------------------------------------------------------------------
# 3.1 Spaced repetition (SM-2 variant)
# ---------------------------------------------------------------------------


@dataclass
class Card:
    q: str
    topic: str
    reps: int = 0
    interval: int = 0
    ease: int = 2500
    due: int = 0
    lapses: int = 0
    last_day: int | None = None
    last_correct: bool | None = None

    def to_json(self) -> dict[str, Any]:
        return {
            "q": self.q,
            "topic": self.topic,
            "reps": self.reps,
            "interval": self.interval,
            "ease": self.ease,
            "due": self.due,
            "lapses": self.lapses,
            "last_day": self.last_day,
        }


def quality(card: Card, a: Attempt, cfg: dict) -> int:
    """q in 0..5: fast-correct 5, slow-correct 4, correct after a lapse 3,
    wrong 1, wrong twice in a row 0."""
    if a.correct:
        if card.last_correct is False:
            return 3
        return 5 if a.ms <= cfg["srs"]["fast_ms"] else 4
    return 0 if card.last_correct is False else 1


def srs_cards(attempts: list[Attempt], cfg: dict) -> dict[str, Card]:
    """Folds the chronological attempt log into one card per question."""
    s = cfg["srs"]
    cards: dict[str, Card] = {}
    for a in attempts:
        card = cards.get(a.q)
        if card is None:
            card = Card(q=a.q, topic=a.topic, ease=s["start_ease"], due=a.day)
            cards[a.q] = card
        card.topic = a.topic
        if (
            a.correct
            and card.last_correct is True
            and card.last_day is not None
            and a.day < card.due
        ):
            # Correct again before it was due: no schedule change.
            card.last_day = a.day
            continue
        q = quality(card, a, cfg)
        if a.correct:
            card.reps += 1
            if card.reps == 1:
                card.interval = s["first_interval"]
            elif card.reps == 2:
                card.interval = s["second_interval"]
            else:
                card.interval = (card.interval * card.ease + 500) // 1000
        else:
            card.reps = 0
            card.interval = s["first_interval"]
            card.lapses += 1
        miss = 5 - q
        card.ease = max(s["min_ease"], card.ease + 100 - miss * (80 + miss * 20))
        card.due = a.day + card.interval
        card.last_day = a.day
        card.last_correct = a.correct
    return cards


def review_cap(daily_minutes: int, cfg: dict) -> int:
    return (daily_minutes * 60) // cfg["srs"]["seconds_per_card"]


def review_queue(
    cards: dict[str, Card],
    questions: list[Question],
    topics: list[Topic],
    today: int,
    daily_minutes: int,
    cfg: dict,
) -> list[str]:
    """Due cards (still in the pack) by overdue days x topic weight."""
    in_pack = {q.id for q in questions}
    weight = {t.id: t.weight for t in topics}
    due = [c for c in cards.values() if c.q in in_pack and c.due <= today]

    def key(c: Card):
        return (-((today - c.due + 1) * weight.get(c.topic, 1.0)), -c.lapses, c.q)

    due.sort(key=key)
    return [c.q for c in due[: review_cap(daily_minutes, cfg)]]


# ---------------------------------------------------------------------------
# 3.3 Topic mastery
# ---------------------------------------------------------------------------


def _decay_table(max_age: int, cfg: dict) -> list[float]:
    f = cfg["mastery"]["decay_per_day"]
    out = [1.0]
    for _ in range(max_age):
        out.append(out[-1] * f)
    return out


@dataclass
class Mastery:
    topic: str
    mastery: float = 0.5
    confidence: float = 0.0
    n: int = 0
    coverage: float = 0.0
    wrong_last7: int = 0

    def to_json(self) -> dict[str, Any]:
        return {
            "topic": self.topic,
            "mastery": self.mastery,
            "confidence": self.confidence,
            "n": self.n,
            "coverage": self.coverage,
            "wrong_last7": self.wrong_last7,
        }


def topic_mastery(
    attempts: list[Attempt],
    questions: list[Question],
    topics: list[Topic],
    today: int,
    cfg: dict,
) -> dict[str, Mastery]:
    m = cfg["mastery"]
    k = m["k"]
    dw = m["difficulty_weights"]
    difficulty = {q.id: q.difficulty for q in questions}
    size: dict[str, int] = {}
    for q in questions:
        size[q.topic] = size.get(q.topic, 0) + 1
    max_age = max([today - a.day for a in attempts] + [0])
    decay = _decay_table(max_age, cfg)
    num: dict[str, float] = {}
    den: dict[str, float] = {}
    n: dict[str, int] = {}
    seen: dict[str, set[str]] = {}
    wrong7: dict[str, int] = {}
    for a in attempts:
        age = today - a.day
        if age < 0:
            age = 0
        d = difficulty.get(a.q, 3)
        d = min(5, max(1, d))
        w = decay[age] * dw[d - 1]
        num[a.topic] = num.get(a.topic, 0.0) + (w if a.correct else 0.0)
        den[a.topic] = den.get(a.topic, 0.0) + w
        n[a.topic] = n.get(a.topic, 0) + 1
        if a.q in difficulty:
            seen.setdefault(a.topic, set()).add(a.q)
        if not a.correct and age < 7:
            wrong7[a.topic] = wrong7.get(a.topic, 0) + 1
    out: dict[str, Mastery] = {}
    for t in topics:
        cnt = n.get(t.id, 0)
        res = Mastery(topic=t.id, n=cnt, wrong_last7=wrong7.get(t.id, 0))
        if cnt > 0 and den[t.id] > 0:
            raw = num[t.id] / den[t.id]
            res.mastery = (raw * cnt + 0.5 * k) / (cnt + k)
            res.confidence = cnt / (cnt + k)
        total = size.get(t.id, 0)
        if total > 0:
            res.coverage = len(seen.get(t.id, ())) / total
        out[t.id] = res
    return out


# ---------------------------------------------------------------------------
# 3.5 Repeated mistakes
# ---------------------------------------------------------------------------


def repeated_mistakes(attempts: list[Attempt], today: int, cfg: dict) -> list[dict[str, Any]]:
    """Wrong >= 2 times in the window, or the same distractor chosen twice
    (ever); cleared after ``clear_streak`` correct answers in a row."""
    r = cfg["repeated"]
    wrong_window: dict[str, int] = {}
    distractor: dict[tuple[str, str], int] = {}
    twice: set[str] = set()
    streak: dict[str, int] = {}
    order: list[str] = []
    for a in attempts:
        if a.q not in streak:
            order.append(a.q)
        if a.correct:
            streak[a.q] = streak.get(a.q, 0) + 1
            continue
        streak[a.q] = 0
        if today - a.day < r["window_days"]:
            wrong_window[a.q] = wrong_window.get(a.q, 0) + 1
        key = (a.q, a.option)
        distractor[key] = distractor.get(key, 0) + 1
        if distractor[key] >= 2:
            twice.add(a.q)
    out = []
    for q in order:
        if streak[q] >= r["clear_streak"]:
            continue
        w = wrong_window.get(q, 0)
        if w >= r["min_wrong"] or q in twice:
            out.append({"q": q, "wrong": w})
    out.sort(key=lambda x: (-x["wrong"], x["q"]))
    return out


# ---------------------------------------------------------------------------
# 3.6 Adaptive selection
# ---------------------------------------------------------------------------


def select_questions(
    questions: list[Question],
    topics: list[Topic],
    attempts: list[Attempt],
    today: int,
    count: int,
    seed: str,
    cfg: dict,
    topic: str | None = None,
) -> list[dict[str, Any]]:
    sc = cfg["selection"]
    cards = srs_cards(attempts, cfg)
    mastery = topic_mastery(attempts, questions, topics, today, cfg)
    repeated = {x["q"] for x in repeated_mistakes(attempts, today, cfg)}
    max_w = 0.0
    for t in topics:
        if t.weight > max_w:
            max_w = t.weight
    weight = {t.id: t.weight for t in topics}
    rng = Mulberry32(fnv1a32(seed))
    scored = []
    for q in sorted(questions, key=lambda x: x.id):
        if topic is not None and q.topic != topic:
            continue
        if q.topic not in mastery:
            continue
        mt = mastery[q.topic]
        card = cards.get(q.id)
        due = 1.0 if card is not None and card.due <= today else 0.0
        rep = 1.0 if q.id in repeated else 0.0
        gap = 1.0 - mt.coverage if card is None else 0.0
        bw = weight[q.topic] / max_w if max_w > 0 else 1.0
        recent = (
            1.0
            if card is not None
            and card.last_day is not None
            and today - card.last_day < sc["recent_days"]
            else 0.0
        )
        jitter = rng.next() * sc["jitter"]
        t_weak = sc["alpha"] * (1.0 - mt.mastery)
        t_due = sc["beta"] * due
        t_rep = sc["gamma"] * rep
        t_gap = sc["delta"] * gap
        s = t_weak + t_due
        s = s + t_rep
        s = s + t_gap
        s = s + sc["epsilon"] * bw
        s = s - sc["zeta"] * recent
        s = s + jitter
        reason = DUE_REVIEW
        best = t_due
        if t_rep > best:
            reason, best = REPEATED_MISTAKE, t_rep
        if t_weak > best:
            reason, best = WEAK_TOPIC, t_weak
        if t_gap > best:
            reason = NOT_STARTED_TOPIC if mt.n == 0 else NEW_QUESTION
            best = t_gap
        scored.append({"q": q.id, "topic": q.topic, "score": s, "reason": reason})
    scored.sort(key=lambda x: (-x["score"], x["q"]))
    return scored[:count]


# ---------------------------------------------------------------------------
# Placement test (onboarding "Boshlangʻich test")
# ---------------------------------------------------------------------------


def placement(questions: list[Question], topics: list[Topic], count: int, seed: str) -> list[str]:
    """One medium-difficulty question per topic (heaviest topics first),
    round-robin until ``count``."""
    rng = Mulberry32(fnv1a32(seed))
    pools: dict[str, list[tuple[int, float, str]]] = {t.id: [] for t in topics}
    for q in sorted(questions, key=lambda x: x.id):
        r = rng.next()
        if q.topic in pools:
            pools[q.topic].append((abs(q.difficulty - 3), r, q.id))
    for p in pools.values():
        p.sort()
    order = sorted(range(len(topics)), key=lambda i: (-topics[i].weight, i))
    out: list[str] = []
    pos = 0
    while len(out) < count:
        took = False
        for i in order:
            pool = pools[topics[i].id]
            if pos < len(pool) and len(out) < count:
                out.append(pool[pos][2])
                took = True
        if not took:
            break
        pos += 1
    return out


# ---------------------------------------------------------------------------
# 3.8 Readiness estimate
# ---------------------------------------------------------------------------


def readiness(
    attempts: list[Attempt],
    exams: list[Exam],
    questions: list[Question],
    topics: list[Topic],
    today: int,
    cfg: dict,
) -> dict[str, Any]:
    r = cfg["readiness"]
    ids = {q.id for q in questions}
    topic_ids = {t.id for t in topics}
    scoped = [a for a in attempts if a.topic in topic_ids]
    n = len(scoped)
    if n < r["min_answers"]:
        return {"state": "need_answers", "answers": n, "exams": len(exams)}
    if len(exams) < r["min_exams"]:
        return {"state": "need_exam", "answers": n, "exams": len(exams)}
    mastery = topic_mastery(scoped, questions, topics, today, cfg)
    num = 0.0
    den = 0.0
    for t in topics:
        num = num + t.weight * mastery[t.id].mastery
        den = den + t.weight
    wm = num / den if den > 0 else 0.0
    seen = {a.q for a in scoped if a.q in ids}
    coverage = len(seen) / len(ids) if ids else 0.0
    cov_factor = r["coverage_floor"] + (1.0 - r["coverage_floor"]) * coverage
    window = exams[-r["exams_window"] :]
    total = 0.0
    for e in window:
        total = total + (1.0 + (e.correct - e.min_correct) / e.question_count)
    sim = total / len(window)
    sim = min(r["sim_max"], max(r["sim_min"], sim))
    value = wm * sim * cov_factor
    value = min(1.0, max(0.0, value))
    conf = n / (n + r["k"])
    half = r["band"] * (1.0 - conf)
    return {
        "state": "ok",
        "answers": n,
        "exams": len(exams),
        "value": value,
        "low": max(0.0, value - half),
        "high": min(1.0, value + half),
        "mastery": wm,
        "coverage": coverage,
        "sim_factor": sim,
    }


# ---------------------------------------------------------------------------
# 3.7 Study plan (14 days, P0)
# ---------------------------------------------------------------------------


@dataclass
class PlanTask:
    kind: str  # review | mistakes | topic | mock_exam
    count: int
    minutes: int
    reason: str
    topic: str | None = None
    params: dict[str, int] = field(default_factory=dict)

    def to_json(self) -> dict[str, Any]:
        return {
            "kind": self.kind,
            "topic": self.topic,
            "count": self.count,
            "minutes": self.minutes,
            "reason": self.reason,
            "params": dict(sorted(self.params.items())),
        }


def _ceil_div(a: int, b: int) -> int:
    return -(-a // b)


def plan_end_day(start_day: int, exam_day: int | None, cfg: dict) -> int:
    end = start_day + cfg["plan"]["days"] - 1
    if exam_day is not None and exam_day - 1 < end:
        end = max(start_day, exam_day - 1)
    return end


def study_plan(
    questions: list[Question],
    topics: list[Topic],
    attempts: list[Attempt],
    start_day: int,
    today: int,
    exam_day: int | None,
    daily_minutes: int,
    mock_minutes: int,
    cfg: dict,
) -> list[dict[str, Any]]:
    """Plan from ``today`` to the plan's last day, built from the learner's
    state as of the start of ``today`` (callers pass attempts before today).
    Missed days are simply re-planned: the plan is always regenerated."""
    p = cfg["plan"]
    spc = cfg["srs"]["seconds_per_card"]
    spq = p["seconds_per_question"]
    cards = srs_cards(attempts, cfg)
    in_pack = {q.id for q in questions}
    mastery = topic_mastery(attempts, questions, topics, today, cfg)
    repeated = repeated_mistakes(attempts, today, cfg)
    repeated = [x for x in repeated if x["q"] in in_pack]
    rep_topics = {cards[x["q"]].topic for x in repeated if x["q"] in cards}
    max_w = 0.0
    for t in topics:
        if t.weight > max_w:
            max_w = t.weight
    need: list[float] = []
    for t in topics:
        mt = mastery[t.id]
        if mt.n == 0:
            base = p["new_topic_need"]
        else:
            base = 1.0 - mt.mastery
            if t.id in rep_topics:
                base = base + p["repeated_bonus"]
        bw = t.weight / max_w if max_w > 0 else 1.0
        need.append(base * (0.5 + 0.5 * bw))
    assigned = [0] * len(topics)
    due_days = sorted(c.due for c in cards.values() if c.q in in_pack)
    reviewed = 0
    end = plan_end_day(start_day, exam_day, cfg)
    days: list[dict[str, Any]] = []
    for d in range(max(today, start_day), end + 1):
        idx = d - start_day
        budget = daily_minutes * 60
        tasks: list[PlanTask] = []
        is_final = d == end
        is_mock = is_final or (idx + 1) % p["mock_every"] == 0
        due_total = 0
        for x in due_days:
            if x <= d:
                due_total += 1
        cap = max(1, (budget // 2) // spc)
        rcount = min(cap, due_total - reviewed)
        if rcount > 0:
            reviewed += rcount
            budget -= rcount * spc
            tasks.append(
                PlanTask(
                    "review",
                    rcount,
                    _ceil_div(rcount * spc, 60),
                    DUE_REVIEW,
                    params={"count": rcount},
                )
            )
        if repeated and idx % p["mistakes_every"] == 0:
            mc = min(len(repeated), p["mistakes_max"])
            budget -= mc * spq
            tasks.append(
                PlanTask(
                    "mistakes",
                    mc,
                    _ceil_div(mc * spq, 60),
                    REPEATED_MISTAKE,
                    params={"count": mc},
                )
            )
        if is_mock:
            budget -= mock_minutes * 60
            if is_final and exam_day is not None:
                tasks.append(
                    PlanTask(
                        "mock_exam",
                        0,
                        mock_minutes,
                        EXAM_DATE_NEAR,
                        params={"days_left": exam_day - d},
                    )
                )
            else:
                tasks.append(PlanTask("mock_exam", 0, mock_minutes, MOCK_EXAM_DUE))
        tq = p["task_questions"]
        topic_tasks = 0
        while (
            topics
            and topic_tasks < p["max_topic_tasks"]
            and (budget >= tq * spq or (topic_tasks == 0 and not is_mock))
        ):
            best = 0
            best_v = need[0] / (1 + assigned[0])
            for i in range(1, len(topics)):
                v = need[i] / (1 + assigned[i])
                if v > best_v:
                    best, best_v = i, v
            assigned[best] += 1
            topic_tasks += 1
            budget -= tq * spq
            t = topics[best]
            mt = mastery[t.id]
            if mt.n == 0:
                reason, params = NOT_STARTED_TOPIC, {}
            elif mt.mastery < cfg["mastery"]["weak_threshold"]:
                reason = WEAK_TOPIC
                params = {
                    "mastery": int(mt.mastery * 100 + 0.5),
                    "wrong": mt.wrong_last7,
                }
            else:
                reason, params = MAINTAIN_TOPIC, {"mastery": int(mt.mastery * 100 + 0.5)}
            tasks.append(
                PlanTask("topic", tq, _ceil_div(tq * spq, 60), reason, topic=t.id, params=params)
            )
        days.append({"day": d, "index": idx, "tasks": [x.to_json() for x in tasks]})
    return days
