"""Import an official rules text as a draft version.

manage.py import_rules rules.json
manage.py import_rules yhq_uz.txt --lang uz_latn --code YHQ --label "172/2022 …"
    --effective-from 2026-10-30 --source-url https://lex.uz/docs/-5953883
    --publication "09/26/596/1084, 30.10.2026"
"""

import json
from pathlib import Path

from django.core.management.base import BaseCommand, CommandError

from apps.content.models import LANGS
from apps.knowledge.services import rules_import as R


class Command(BaseCommand):
    help = "Import an official rules text (JSON or numbered plain text) as a draft version."

    def add_arguments(self, p):
        p.add_argument("path", type=Path)
        p.add_argument("--lang", choices=LANGS)
        for name in ("code", "title", "label", "effective-from", "source-url", "publication"):
            p.add_argument(f"--{name}", default="")

    def handle(self, path, **o):
        text = path.read_text(encoding="utf-8")
        if path.suffix == ".json":
            data = json.loads(text)
        else:
            if not o["lang"]:
                raise CommandError("--lang is required for a plain-text file")
            data = {
                "format": R.FORMAT,
                "document": {"code": o["code"], "title": o["title"]},
                "version": {
                    "label": o["label"],
                    "effective_from": o["effective_from"],
                    "source_url": o["source_url"],
                    "official_publication_ref": o["publication"],
                },
                "clauses": R.parse_rules_text(text, o["lang"]),
            }
        try:
            ver = R.import_rules(data)
        except R.RulesImportError as exc:
            raise CommandError(str(exc)) from exc
        self.stdout.write(
            f"{ver}: draft with {ver.clauses.count()} clauses. Compare it with the official "
            f"text, then: manage.py build_knowledge_base --activate {ver.pk}"
        )
