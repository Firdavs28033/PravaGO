"""Prepare AI explanations ahead of time, so learners hit the cache and
editors can review them. Spends money with a paid provider (within
AI_MONTHLY_BUDGET_USD): run it only when the PO has approved the budget."""

from collections import Counter

from django.core.management.base import BaseCommand, CommandError

from apps.ai_tutor.providers import get_provider
from apps.ai_tutor.services import tutor
from apps.content.models import LANGS, Question


class Command(BaseCommand):
    help = "Generate missing universal AI explanations for published questions."

    def add_arguments(self, p):
        p.add_argument("--limit", type=int, default=20, help="questions to process")
        p.add_argument("--lang", choices=LANGS, action="append")

    def handle(self, limit, lang, **_):
        if get_provider() is None:
            raise CommandError("AI_PROVIDER is disabled.")
        ids = Question.objects.filter(status=Question.Status.PUBLISHED).values_list(
            "current_published_revision_id", flat=True
        )
        done = Counter()
        for rev_id in ids[:limit]:
            rev = tutor.get_revision(rev_id)
            for code in lang or LANGS:
                r = tutor.explain(None, rev, code)
                done[r["fallback_reason"] or f"{r['source']}/{r['cache']}"] += 1
        self.stdout.write(", ".join(f"{k}: {v}" for k, v in sorted(done.items())) or "nothing")
