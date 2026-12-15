from pathlib import Path

from django.core.management.base import BaseCommand

from apps.content.services.pack_vectors import build_vectors, dumps


class Command(BaseCommand):
    help = "Write the shared pack-verifier test vectors (deterministic)."

    def add_arguments(self, parser):
        parser.add_argument("--out", required=True)

    def handle(self, *args, **o):
        out = Path(o["out"])
        out.parent.mkdir(parents=True, exist_ok=True)
        out.write_text(dumps(build_vectors()), encoding="utf-8")
        self.stdout.write(f"Wrote {out}")
