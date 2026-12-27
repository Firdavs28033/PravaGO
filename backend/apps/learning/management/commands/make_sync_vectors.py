import json
from pathlib import Path

from django.conf import settings
from django.core.management.base import BaseCommand

from apps.learning.sync_vectors import build


class Command(BaseCommand):
    help = "Regenerate mobile/test/fixtures/sync_vectors.json (canonical JSON hashes)."

    def handle(self, *args, **options):
        out = Path(settings.BASE_DIR).parent / "mobile" / "test" / "fixtures" / "sync_vectors.json"
        out.write_text(json.dumps(build(), ensure_ascii=False, indent=1) + "\n", encoding="utf-8")
        self.stdout.write(f"wrote {out}")
