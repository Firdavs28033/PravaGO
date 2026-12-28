from collections import Counter
from pathlib import Path

from django.core.management.base import BaseCommand, CommandError

from apps.content.services.importer import ImportFailed, draft_author, import_file, system_users


class Command(BaseCommand):
    help = "Validate and import a pravago-content-import/1 JSON file (all-or-nothing)."

    def add_arguments(self, parser):
        parser.add_argument("path")
        parser.add_argument("--media-root", help="Defaults to the JSON file's directory")
        parser.add_argument(
            "--publish-synthetic",
            action="store_true",
            help="Run the review workflow automatically. Synthetic fixtures only.",
        )

        parser.add_argument(
            "--drafts",
            action="store_true",
            help="Accept unfinished items (unreviewed translations, missing alt text) as drafts. "
            "They cannot be sent to review until they are complete.",
        )

    def handle(self, *args, **o):
        author, reviewer = system_users() if o["publish_synthetic"] else (draft_author(), None)
        try:
            result = import_file(
                Path(o["path"]),
                author=author,
                media_root=Path(o["media_root"]) if o["media_root"] else None,
                publish_synthetic=o["publish_synthetic"],
                reviewer=reviewer,
                drafts=o["drafts"],
            )
        except ImportFailed as e:
            raise CommandError(f"Import rejected ({len(e.issues)} errors):\n{e}") from e
        if o["drafts"]:
            for code, n in sorted(Counter(w.code for w in result.warnings).items()):
                self.stderr.write(f"to finish [{code}]: {n}")
        else:
            for w in result.warnings:
                self.stderr.write(f"warning [{w.code}] {w.message}")
        self.stdout.write(
            f"Imported {result.questions} questions, {result.tickets} tickets, "
            f"{result.signs} signs, {result.media} media assets."
        )
