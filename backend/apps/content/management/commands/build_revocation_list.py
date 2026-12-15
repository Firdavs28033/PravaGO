from datetime import UTC, datetime
from pathlib import Path

from django.core.management.base import BaseCommand

from apps.content.models import PackRevocation
from apps.content.services import signing


class Command(BaseCommand):
    help = "Publish a root-signed revocation list for a channel."

    def add_arguments(self, parser):
        parser.add_argument("--channel", required=True)
        parser.add_argument("--list-version", type=int, required=True)
        parser.add_argument("--root-key-id", required=True)
        parser.add_argument("--root-key-file", required=True)
        parser.add_argument("--out", required=True)

    def handle(self, *args, **o):
        rows = PackRevocation.objects.filter(channel=o["channel"])
        encoded = signing.make_revocation_list(
            signing.private_from_b64(Path(o["root_key_file"]).read_text()),
            root_key_id=o["root_key_id"],
            channel=o["channel"],
            list_version=o["list_version"],
            issued_at=datetime.now(UTC),
            revoked_pack_versions=[
                r.revoked_pack_version for r in rows if r.revoked_pack_version is not None
            ],
            revoked_key_ids=[r.revoked_key_id for r in rows if r.revoked_key_id],
        )
        rows.update(published_in_list_version=o["list_version"])
        out = Path(o["out"])
        out.parent.mkdir(parents=True, exist_ok=True)
        out.write_text(encoded + "\n")
        self.stdout.write(f"Wrote revocation list v{o['list_version']} to {out}")
