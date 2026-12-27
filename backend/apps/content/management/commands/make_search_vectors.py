from pathlib import Path

from django.conf import settings
from django.core.management.base import BaseCommand

from apps.content.services.search_vectors import build, dumps


class Command(BaseCommand):
    help = "Regenerate mobile/test/fixtures/search_vectors.json."

    def handle(self, *args, **options):
        out = Path(settings.BASE_DIR).parent / "mobile/test/fixtures/search_vectors.json"
        out.write_text(dumps(build()), encoding="utf-8")
        self.stdout.write(f"wrote {out}")
