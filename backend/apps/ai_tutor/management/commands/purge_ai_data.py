from django.core.management.base import BaseCommand

from apps.ai_tutor.services import review


class Command(BaseCommand):
    help = "Delete AI chat messages after 30 days and AI cost rows after 13 months (run daily)."

    def handle(self, **_):
        m, r = review.purge_expired()
        self.stdout.write(f"deleted {m} messages, {r} request rows")
