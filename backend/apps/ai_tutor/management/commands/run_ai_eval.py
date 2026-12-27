"""Evaluate the AI tutor.

manage.py run_ai_eval ../content/fixtures/synthetic/ai_eval.json
    Retrieval and refusal on the file's own rules (rolled back afterwards).
manage.py run_ai_eval --export sheet.csv --limit 100
    Answers for published questions, for an instructor to judge. Uses the
    configured provider: costs money with a paid one.
manage.py run_ai_eval --score sheet.csv
"""

import csv
import json
from pathlib import Path

from django.core.management.base import BaseCommand, CommandError
from django.db import transaction

from apps.ai_tutor.services import evaluation as E
from apps.ai_tutor.services import tutor
from apps.content.models import LANGS, Question, RuleDocumentVersion
from apps.knowledge.services import kb, rules_import

FIELDS = [
    "code", "lang", "question", "answer", "per_option", "rules", "source", "correct", "cited",
    "note",
]  # fmt: skip


class Command(BaseCommand):
    help = "Evaluate AI retrieval, refusals and (with an instructor) answer quality."

    def add_arguments(self, p):
        p.add_argument("path", type=Path, nargs="?")
        p.add_argument("--export", type=Path)
        p.add_argument("--score", type=Path)
        p.add_argument("--limit", type=int, default=100)

    def handle(self, path=None, export=None, score=None, limit=100, **_):
        if score:
            with score.open(encoding="utf-8", newline="") as f:
                self.stdout.write(json.dumps(E.score_sheet(list(csv.DictReader(f)))))
        elif export:
            self._export(export, limit)
        elif path:
            self._retrieval(json.loads(path.read_text(encoding="utf-8")))
        else:
            raise CommandError("Give an evaluation file, --export or --score.")

    def _retrieval(self, data):
        if data.get("format") != E.FORMAT:
            raise CommandError("Unsupported evaluation file.")
        with transaction.atomic():
            A = RuleDocumentVersion.Status
            RuleDocumentVersion.objects.filter(status=A.ACTIVE).update(status=A.SUPERSEDED)
            rules_import.activate(rules_import.import_rules(E.rules_payload(data)), actor=None)
            kb.build()
            result = E.evaluate_retrieval(data)
            transaction.set_rollback(True)
        self.stdout.write(json.dumps(result, ensure_ascii=False, indent=1))

    def _export(self, path, limit):
        qs = Question.objects.filter(status=Question.Status.PUBLISHED)[:limit]
        with path.open("w", encoding="utf-8", newline="") as f:
            w = csv.DictWriter(f, FIELDS)
            w.writeheader()
            for i, q in enumerate(qs):
                lang = LANGS[i % len(LANGS)]
                rev = tutor.get_revision(q.current_published_revision_id)
                r = tutor.explain(None, rev, lang)
                w.writerow(
                    {
                        "code": q.public_code,
                        "lang": lang,
                        "question": tutor.question_text(rev, lang),
                        "answer": r["correct_reasoning"],
                        "per_option": " / ".join(o["reason"] for o in r["per_option"]),
                        "rules": ", ".join(
                            f"{x['document']} {x['clause']}" for x in r["rule_refs"]
                        ),
                        "source": r["source"],
                    }
                )
        self.stdout.write(f"{len(qs)} answers written to {path}")
