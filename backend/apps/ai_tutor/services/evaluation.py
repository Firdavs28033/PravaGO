"""AI quality evaluation (TEST_PLAN, ROADMAP Phase 6).

Two separate things are measured:
- automatic: does retrieval find the expected clause, and are questions
  outside the rules refused;
- human: an instructor judges every answer in the exported sheet. Only that
  verdict counts for the "≥ 95 % correct" criterion.
"""

from __future__ import annotations

from collections.abc import Iterator
from dataclasses import dataclass
from typing import Any

from django.conf import settings

from apps.content.models import LANGS
from apps.content.services.text import uz_latn_to_cyrl
from apps.knowledge.services import kb as knowledge

FORMAT = "pravago-ai-eval/1"


@dataclass(frozen=True)
class Case:
    question: str
    lang: str
    clause: str | None  # None: must be refused


def rules_payload(data: dict[str, Any]) -> dict[str, Any]:
    clauses = []
    for c in data["clauses"]:
        texts = {**{k: c[k] for k in ("uz_latn", "ru")}, "uz_cyrl": uz_latn_to_cyrl(c["uz_latn"])}
        clauses += [{"ref": c["ref"], "lang": k, "text": v} for k, v in texts.items()]
    return {**data["rules"], "clauses": clauses}


def cases(data: dict[str, Any]) -> Iterator[Case]:
    def both(items: list[str], clause: str | None) -> Iterator[Case]:
        for q in items:
            yield Case(q, "uz_latn", clause)
            yield Case(uz_latn_to_cyrl(q), "uz_cyrl", clause)

    for c in data["clauses"]:
        yield from both(c["ask_uz"], c["ref"])
        yield from (Case(q, "ru", c["ref"]) for q in c["ask_ru"])
    yield from both(data["out_of_scope"]["uz_latn"], None)
    yield from (Case(q, "ru", None) for q in data["out_of_scope"]["ru"])


def evaluate_retrieval(data: dict[str, Any]) -> dict[str, Any]:
    base = knowledge.active()
    if base is None:
        raise ValueError("No active knowledge base.")
    out: dict[str, Any] = {"misses": [], "accepted_out_of_scope": [], "langs": {}}
    total = {k: [0, 0, 0, 0] for k in LANGS}  # in-scope ok/all, refused/all
    for case in cases(data):
        hits = [
            h
            for h in knowledge.search(base, case.question, case.lang, limit=3)
            if h.confidence >= settings.AI_MIN_CONFIDENCE
        ]
        t = total[case.lang]
        if case.clause is None:
            t[3] += 1
            if hits:
                out["accepted_out_of_scope"].append((case.lang, case.question))
            else:
                t[2] += 1
        else:
            t[1] += 1
            if case.clause in {h.clause for h in hits}:
                t[0] += 1
            else:
                out["misses"].append((case.lang, case.clause, case.question))
    for k, (a, b, c, d) in total.items():
        out["langs"][k] = {"found": a, "in_scope": b, "refused": c, "out_of_scope": d}
    ok, n, refused, oos = (sum(t[i] for t in total.values()) for i in range(4))
    out["recall"], out["refusal_rate"], out["cases"] = ok / n, refused / oos, n + oos
    return out


def score_sheet(rows: list[dict[str, str]]) -> dict[str, float]:
    """Instructor verdicts: ``correct`` and ``cited`` are yes/no per row."""
    judged = [r for r in rows if r["correct"].strip() and r["cited"].strip()]
    good = [r for r in judged if r["correct"].strip() == r["cited"].strip() == "yes"]
    return {
        "rows": len(rows),
        "judged": len(judged),
        "accepted_share": len(good) / len(judged) if judged else 0.0,
    }
