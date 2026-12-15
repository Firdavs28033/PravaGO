"""Create a root key and a pack-signing key for a NON-production channel.

    python manage.py content_keys --out ../.keys/dev --root-key-id root-dev-1 --key-id cpk-dev-1

Private keys are written to --out (git-ignored) with 0600 permissions and are
never stored in the database. Production keys must be generated offline as
described in docs/ARCHITECTURE.md §4.3.2, not with this command.
"""

import os
from datetime import UTC, datetime, timedelta
from pathlib import Path

from django.core.management.base import BaseCommand

from apps.content.models import SigningKey
from apps.content.services import signing


def _write_secret(path: Path, text: str) -> None:
    fd = os.open(path, os.O_WRONLY | os.O_CREAT | os.O_TRUNC, 0o600)
    with os.fdopen(fd, "w") as f:
        f.write(text + "\n")


class Command(BaseCommand):
    help = "Generate dev/staging root + pack-signing keys (private keys stay on disk)."

    def add_arguments(self, parser):
        parser.add_argument("--out", required=True)
        parser.add_argument("--root-key-id", required=True)
        parser.add_argument("--key-id", required=True)
        parser.add_argument("--valid-days", type=int, default=365)
        parser.add_argument(
            "--root-key-file", help="Reuse an existing root private key instead of creating one"
        )

    def handle(self, *args, **o):
        out = Path(o["out"])
        out.mkdir(parents=True, exist_ok=True)
        if o["root_key_file"]:
            root = signing.private_from_b64(Path(o["root_key_file"]).read_text())
        else:
            root = signing.generate_key()
            _write_secret(out / f"{o['root_key_id']}.key", signing.private_to_b64(root))
        (out / f"{o['root_key_id']}.pub").write_text(signing.public_b64(root) + "\n")

        key = signing.generate_key()
        _write_secret(out / f"{o['key_id']}.key", signing.private_to_b64(key))
        now = datetime.now(UTC).replace(microsecond=0)
        until = now + timedelta(days=o["valid_days"])
        cert = signing.make_key_certificate(
            root,
            root_key_id=o["root_key_id"],
            key_id=o["key_id"],
            public_key=signing.public_b64(key),
            valid_from=now,
            valid_until=until,
        )
        SigningKey.objects.update_or_create(
            key_id=o["key_id"],
            defaults={
                "public_key": signing.public_b64(key),
                "key_certificate": cert,
                "status": SigningKey.Status.ACTIVE,
                "valid_from": now,
                "valid_until": until,
            },
        )
        self.stdout.write(f"root public key ({o['root_key_id']}): {signing.public_b64(root)}")
        self.stdout.write(f"signing key {o['key_id']} registered; private keys in {out}")
