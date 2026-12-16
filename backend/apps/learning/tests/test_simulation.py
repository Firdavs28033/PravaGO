"""Acceptance simulation (ROADMAP Phase 4, SMART_LEARNING_ENGINE §6):
over synthetic learner profiles, the weakest topics receive >= 40 % of the
topic practice in plan days 1-5.

Each simulated learner has a hidden ability per topic. They take the
placement test, then for five days follow the generated plan exactly:
reviews from the due queue, repeated-mistake sessions, topic practice through
adaptive selection, and mock exams. Answers are drawn from a seeded random
generator, so the run is reproducible. All data is synthetic.
"""

import random

from apps.learning import engine as e

CFG = e.LEARNING_CONFIG_V1
START = 20800
N_TOPICS = 11
WEAK = 3  # "weakest topics" = the 3 lowest true abilities


def _content(rng):
    topics = [e.Topic(f"t{i:02d}", rng.choice([1.0, 1.0, 1.5, 2.0])) for i in range(N_TOPICS)]
    questions = [
        e.Question(f"{t.id}-q{j:02d}", t.id, rng.randint(1, 5)) for t in topics for j in range(20)
    ]
    return topics, questions


def _answer(rng, ability, q, day):
    correct = rng.random() < ability[q.topic]
    return e.Attempt(
        q.id, q.topic, correct, "ok" if correct else rng.choice(["d1", "d2"]), 9000, day
    )


def simulate(seed: int, daily_minutes: int) -> tuple[int, int]:
    rng = random.Random(seed)  # noqa: S311 - simulation, not security
    topics, questions = _content(rng)
    by_id = {q.id: q for q in questions}
    levels = [0.2, 0.3, 0.35] + [rng.uniform(0.6, 0.95) for _ in range(N_TOPICS - 3)]
    rng.shuffle(levels)
    ability = {t.id: levels[i] for i, t in enumerate(topics)}
    weakest = {t.id for t in sorted(topics, key=lambda t: ability[t.id])[:WEAK]}

    attempts: list[e.Attempt] = []
    for qid in e.placement(questions, topics, 10, f"placement-{seed}"):
        attempts.append(_answer(rng, ability, by_id[qid], START - 1))
    # Some earlier free practice so mastery has signal.
    for _ in range(60):
        attempts.append(_answer(rng, ability, rng.choice(questions), START - 1))

    weak_q = total_q = 0
    for day in range(START, START + 5):
        plan = e.study_plan(questions, topics, attempts, START, day, None, daily_minutes, 25, CFG)
        assert plan[0]["day"] == day
        for task in plan[0]["tasks"]:
            if task["kind"] == "topic":
                picked = e.select_questions(
                    questions,
                    topics,
                    attempts,
                    day,
                    task["count"],
                    f"{seed}-{day}",
                    CFG,
                    topic=task["topic"],
                )
                total_q += len(picked)
                if task["topic"] in weakest:
                    weak_q += len(picked)
                for p in picked:
                    attempts.append(_answer(rng, ability, by_id[p["q"]], day))
            elif task["kind"] == "review":
                cards = e.srs_cards(attempts, CFG)
                for qid in e.review_queue(cards, questions, topics, day, daily_minutes, CFG)[
                    : task["count"]
                ]:
                    attempts.append(_answer(rng, ability, by_id[qid], day))
            elif task["kind"] == "mistakes":
                for x in e.repeated_mistakes(attempts, day, CFG)[: task["count"]]:
                    if x["q"] in by_id:
                        attempts.append(_answer(rng, ability, by_id[x["q"]], day))
            elif task["kind"] == "mock_exam":
                for q in rng.sample(questions, 20):
                    attempts.append(_answer(rng, ability, q, day))
    return weak_q, total_q


def test_weakest_topics_get_at_least_40_percent_of_practice_in_days_1_to_5():
    shares = []
    for seed in range(40):
        for minutes in (15, 30, 45):
            weak_q, total_q = simulate(seed, minutes)
            assert total_q > 0
            shares.append(weak_q / total_q)
    # Every single profile meets the bar, not just the average.
    assert min(shares) >= 0.40, sorted(shares)[:5]
    # Baseline without prioritisation would be 3/11 = 27 %.
    assert sum(shares) / len(shares) > 0.45
