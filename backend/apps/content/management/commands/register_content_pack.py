from datetime import UTC, datetime
from pathlib import Path

from django.core.management.base import BaseCommand, CommandError

from apps.content.services.pack_catalog import RegistrationRefused, register_pack


class Command(BaseCommand):
    help = "Verify a pack signed elsewhere and publish it through the content API."

    def add_arguments(self, parser):
        parser.add_argument("manifest", help="Path to <version>.manifest.json")
        parser.add_argument(
            "--root-key",
            action="append",
            required=True,
            metavar="ID=PUBLIC_KEY",
            help="Trusted root public key (base64), as embedded in the app; repeatable",
        )

    def handle(self, *args, **o):
        roots = dict(k.split("=", 1) for k in o["root_key"])
        try:
            pack = register_pack(Path(o["manifest"]), root_public_keys=roots, now=datetime.now(UTC))
        except (RegistrationRefused, OSError, ValueError) as e:
            raise CommandError(str(e)) from e
        self.stdout.write(
            f"Registered {pack}: {pack.size_bytes} bytes, "
            f"{pack.revisions.count()} revisions known to this database"
        )
