"""Reference pack verifier (same rules as the mobile app's PackVerifier).

Used by tests and tooling to prove that the acceptance rules of
docs/ARCHITECTURE.md §4.3.1 hold for packs this backend builds.
"""

import hashlib
import json
from dataclasses import dataclass, field
from datetime import UTC, datetime

from . import signing

SUPPORTED_SCHEMA_VERSIONS = {4, 5}


class Rejection:
    BAD_CERTIFICATE = "bad_certificate"
    CERTIFICATE_EXPIRED = "certificate_expired"
    KEY_REVOKED = "key_revoked"
    BAD_SIGNATURE = "bad_signature"
    HASH_MISMATCH = "hash_mismatch"
    WRONG_CHANNEL = "wrong_channel"
    SYNTHETIC_NOT_ALLOWED = "synthetic_not_allowed"
    UNREVIEWED_NOT_ALLOWED = "unreviewed_not_allowed"
    UNSUPPORTED_SCHEMA = "unsupported_schema"
    APP_TOO_OLD = "app_too_old"
    ROLLBACK = "rollback"
    PACK_REVOKED = "pack_revoked"
    MALFORMED = "malformed"


@dataclass
class Verdict:
    accepted: bool
    reason: str | None = None
    expired: bool = False
    manifest: dict = field(default_factory=dict)


@dataclass
class RevocationList:
    list_version: int = 0
    revoked_pack_versions: frozenset = frozenset()
    revoked_key_ids: frozenset = frozenset()


def parse_revocation_list(
    encoded: str, *, channel: str, root_public_keys: dict[str, str], min_list_version: int = 0
) -> RevocationList | None:
    try:
        doc = signing.SignedDocument.decode(encoded)
        body = json.loads(doc.body)
        root = root_public_keys.get(body.get("root_key_id"))
    except (ValueError, KeyError, TypeError, AttributeError):
        return None
    if (
        root is None
        or body.get("format") != signing.REVOCATION_FORMAT
        or body.get("channel") != channel
        or body.get("list_version", -1) < min_list_version
        or not signing.verify(root, doc.body, doc.signature)
    ):
        return None
    return RevocationList(
        body["list_version"],
        frozenset(body["revoked_pack_versions"]),
        frozenset(body["revoked_key_ids"]),
    )


def parse_app_version(v: str) -> tuple:
    return tuple(int(p) for p in v.split("+")[0].split("-")[0].split("."))


def _ts(text: str) -> datetime:
    return datetime.strptime(text, "%Y-%m-%dT%H:%M:%SZ").replace(tzinfo=UTC)


def verify_pack(**kwargs) -> Verdict:
    """Verify a pack; any structurally invalid input is rejected as malformed."""
    try:
        return _verify_pack(**kwargs)
    except (KeyError, TypeError, ValueError, AttributeError):
        return Verdict(False, Rejection.MALFORMED)


def _verify_pack(
    *,
    manifest_bytes: bytes,
    signature: str,
    pack_bytes: bytes,
    root_public_keys: dict[str, str],
    channel: str,
    allow_synthetic: bool,
    allow_unreviewed: bool = False,
    app_version: str,
    highest_accepted_version: int,
    revocations: RevocationList | None = None,
    now: datetime,
) -> Verdict:
    revocations = revocations or RevocationList()
    try:
        m = json.loads(manifest_bytes)
        if signing.canonical_json(m) != manifest_bytes:
            return Verdict(False, Rejection.MALFORMED)
    except ValueError:
        return Verdict(False, Rejection.MALFORMED)

    cert = signing.verify_key_certificate(
        m.get("key_certificate", ""), root_public_keys=root_public_keys
    )
    if cert is None or cert.get("key_id") != m.get("signing_key_id"):
        return Verdict(False, Rejection.BAD_CERTIFICATE, manifest=m)
    if not _ts(cert["valid_from"]) <= _ts(m["issued_at"]) <= _ts(cert["valid_until"]):
        return Verdict(False, Rejection.CERTIFICATE_EXPIRED, manifest=m)
    if m["signing_key_id"] in revocations.revoked_key_ids:
        return Verdict(False, Rejection.KEY_REVOKED, manifest=m)
    if not signing.verify(cert["public_key"], manifest_bytes, signature):
        return Verdict(False, Rejection.BAD_SIGNATURE, manifest=m)
    if hashlib.sha256(pack_bytes).hexdigest() != m["sha256"]:
        return Verdict(False, Rejection.HASH_MISMATCH, manifest=m)
    if m["channel"] != channel:
        return Verdict(False, Rejection.WRONG_CHANNEL, manifest=m)
    if m["contains_synthetic"] and not allow_synthetic:
        return Verdict(False, Rejection.SYNTHETIC_NOT_ALLOWED, manifest=m)
    if m["schema_version"] not in SUPPORTED_SCHEMA_VERSIONS:
        return Verdict(False, Rejection.UNSUPPORTED_SCHEMA, manifest=m)
    if m["contains_unreviewed"] is not False and not allow_unreviewed:
        return Verdict(False, Rejection.UNREVIEWED_NOT_ALLOWED, manifest=m)
    if parse_app_version(app_version) < parse_app_version(m["minimum_app_version"]):
        return Verdict(False, Rejection.APP_TOO_OLD, manifest=m)
    if m["pack_version"] in revocations.revoked_pack_versions:
        return Verdict(False, Rejection.PACK_REVOKED, manifest=m)
    if m["pack_version"] < highest_accepted_version:
        return Verdict(False, Rejection.ROLLBACK, manifest=m)
    # Expired packs stay usable (offline learning is never blocked) but are flagged.
    return Verdict(True, None, expired=now > _ts(m["expires_at"]), manifest=m)
