"""Published packs as the app sees them (docs/API_SPECIFICATION.md §2.2).

Pack files live under ``CONTENT_PACK_ROOT/<channel>/`` exactly as the pack
builder writes them. The server only distributes them: trust comes from the
signature chain that the app verifies, not from this API.
"""

import json
import shutil
import sqlite3
from datetime import datetime
from pathlib import Path

from django.conf import settings
from django.db import transaction

from ..models import ContentPack, PackRevocation, QuestionRevision, SigningKey
from . import signing
from .pack_verifier import parse_app_version, verify_pack

REVOCATIONS_FILE = "revocations.txt"


class RegistrationRefused(Exception):
    pass


def pack_file(channel: str, pack_version: int) -> Path:
    return Path(settings.CONTENT_PACK_ROOT) / channel / f"{pack_version}.sqlite"


def available_packs(channel: str):
    """Published, not revoked (by version or by signing key), newest first."""
    revoked = PackRevocation.objects.filter(channel=channel)
    return (
        ContentPack.objects.filter(channel=channel, status=ContentPack.Status.PUBLISHED)
        .exclude(signing_key__status=SigningKey.Status.REVOKED)
        .exclude(
            pack_version__in=revoked.filter(revoked_pack_version__isnull=False).values(
                "revoked_pack_version"
            )
        )
        .exclude(signing_key_id__in=revoked.exclude(revoked_key_id="").values("revoked_key_id"))
        .order_by("-pack_version")
    )


def latest_pack(channel: str, *, schema_version: int, app_version: str) -> ContentPack | None:
    """Newest pack this app version can open whose file is really there."""
    app = parse_app_version(app_version)
    for pack in available_packs(channel).filter(schema_version=schema_version):
        if (
            parse_app_version(pack.minimum_app_version) <= app
            and pack_file(channel, pack.pack_version).is_file()
        ):
            return pack
    return None


def revocation_list(channel: str) -> str | None:
    path = Path(settings.CONTENT_PACK_ROOT) / channel / REVOCATIONS_FILE
    return path.read_text().strip() if path.is_file() else None


@transaction.atomic
def register_pack(
    manifest_path: Path, *, root_public_keys: dict[str, str], now: datetime
) -> ContentPack:
    """Publish a pack that was built and signed elsewhere (e.g. offline).

    Verifies it like the app does, records it and copies the file into
    ``CONTENT_PACK_ROOT``.
    """
    base = manifest_path.name.removesuffix(".manifest.json")
    manifest_bytes = manifest_path.read_bytes()
    signature = (manifest_path.parent / f"{base}.sig").read_text().strip()
    source = manifest_path.parent / f"{base}.sqlite"
    m = json.loads(manifest_bytes)
    channel = m.get("channel")
    if channel not in settings.CONTENT_CHANNELS:
        raise RegistrationRefused(f"This server does not serve channel {channel!r}")
    verdict = verify_pack(
        manifest_bytes=manifest_bytes,
        signature=signature,
        pack_bytes=source.read_bytes(),
        root_public_keys=root_public_keys,
        channel=channel,
        allow_synthetic=channel in ("dev", "staging"),
        allow_unreviewed=channel == "dev",
        app_version=m.get("minimum_app_version", ""),
        highest_accepted_version=0,
        now=now,
    )
    if not verdict.accepted:
        raise RegistrationRefused(f"Pack refused: {verdict.reason}")
    if verdict.expired:
        raise RegistrationRefused("Pack has expired")
    if ContentPack.objects.filter(channel=channel, pack_version__gte=m["pack_version"]).exists():
        raise RegistrationRefused("The same or a newer pack version is already registered")

    cert = signing.verify_key_certificate(m["key_certificate"], root_public_keys=root_public_keys)
    key, _ = SigningKey.objects.get_or_create(
        key_id=m["signing_key_id"],
        defaults={
            "public_key": cert["public_key"],
            "key_certificate": m["key_certificate"],
            "status": SigningKey.Status.ACTIVE,
            "valid_from": datetime.fromisoformat(cert["valid_from"]),
            "valid_until": datetime.fromisoformat(cert["valid_until"]),
        },
    )
    if key.status == SigningKey.Status.REVOKED or key.public_key != cert["public_key"]:
        raise RegistrationRefused("The signing key is revoked or differs from the registered one")
    pack = ContentPack.objects.create(
        channel=channel,
        pack_version=m["pack_version"],
        schema_version=m["schema_version"],
        languages=m["languages"],
        sha256=m["sha256"],
        size_bytes=m["size_bytes"],
        signing_key=key,
        manifest=manifest_bytes.decode(),
        signature=signature,
        minimum_app_version=m["minimum_app_version"],
        issued_at=datetime.fromisoformat(m["issued_at"]),
        expires_at=datetime.fromisoformat(m["expires_at"]),
        storage_key=f"packs/{channel}/{m['pack_version']}.sqlite",
        contains_synthetic=m["contains_synthetic"],
        contains_unreviewed=m["contains_unreviewed"],
        status=ContentPack.Status.PUBLISHED,
    )
    pack.revisions.set(_known_revisions(source))
    target = pack_file(channel, pack.pack_version)
    target.parent.mkdir(parents=True, exist_ok=True)
    if target.resolve() != source.resolve():
        shutil.copyfile(source, target)
    return pack


def _known_revisions(sqlite_path: Path):
    con = sqlite3.connect(f"file:{sqlite_path}?mode=ro", uri=True)
    try:
        ids = [r[0] for r in con.execute("SELECT revision_id FROM questions")]
    finally:
        con.close()
    return QuestionRevision.objects.filter(id__in=ids)
