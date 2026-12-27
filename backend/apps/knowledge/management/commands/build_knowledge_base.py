"""Activate a checked rules version (optional) and rebuild the search index."""

from django.core.exceptions import ValidationError
from django.core.management.base import BaseCommand, CommandError
from django.db import transaction

from apps.content.models import RuleDocumentVersion
from apps.knowledge.services import kb, rules_import


class Command(BaseCommand):
    help = "Index the active rule documents as a new knowledge-base version."

    def add_arguments(self, p):
        p.add_argument("--activate", metavar="VERSION_ID", help="draft rules version to activate")

    def handle(self, activate=None, **_):
        try:
            with transaction.atomic():
                if activate:
                    ver = RuleDocumentVersion.objects.get(pk=activate)
                    affected = rules_import.activate(ver, actor=None)
                    if affected:
                        self.stdout.write("Re-check these questions: " + ", ".join(affected))
                base, created = kb.build()
        except (ValidationError, RuleDocumentVersion.DoesNotExist, kb.KnowledgeBaseError) as exc:
            raise CommandError(str(exc)) from exc
        self.stdout.write(
            f"{base}: {base.chunk_count} chunks" + ("" if created else " (unchanged)")
        )
