"""Ed25519 signing for content packs (docs/ARCHITECTURE.md §4.3.1-4.3.2).

Two-tier trust:
- root key (offline) signs key certificates and revocation lists;
- pack-signing key signs pack manifests.

Everything signed is *canonical JSON*: UTF-8, keys sorted, no insignificant
whitespace. The mobile verifier (mobile/lib/core/content/pack_verifier.dart)
implements the same rules.

Private keys are only ever passed in as files/env by the operator; they are
never stored in the database or the repository.
"""

import base64
import json
from dataclasses import dataclass
from datetime import UTC, datetime

from cryptography.exceptions import InvalidSignature
from cryptography.hazmat.primitives import serialization
from cryptography.hazmat.primitives.asymmetric.ed25519 import (
    Ed25519PrivateKey,
    Ed25519PublicKey,
)

CERT_FORMAT = "pravago-key-certificate/1"
REVOCATION_FORMAT = "pravago-revocation-list/1"


def canonical_json(obj) -> bytes:
    return json.dumps(obj, ensure_ascii=False, sort_keys=True, separators=(",", ":")).encode()


def b64(data: bytes) -> str:
    return base64.b64encode(data).decode()


def unb64(text: str) -> bytes:
    return base64.b64decode(text.encode(), validate=True)


def iso(ts: datetime) -> str:
    return ts.astimezone(UTC).strftime("%Y-%m-%dT%H:%M:%SZ")


def generate_key() -> Ed25519PrivateKey:
    return Ed25519PrivateKey.generate()


def public_b64(key: Ed25519PrivateKey | Ed25519PublicKey) -> str:
    pub = key.public_key() if isinstance(key, Ed25519PrivateKey) else key
    return b64(pub.public_bytes(serialization.Encoding.Raw, serialization.PublicFormat.Raw))


def private_to_b64(key: Ed25519PrivateKey) -> str:
    return b64(
        key.private_bytes(
            serialization.Encoding.Raw,
            serialization.PrivateFormat.Raw,
            serialization.NoEncryption(),
        )
    )


def private_from_b64(text: str) -> Ed25519PrivateKey:
    return Ed25519PrivateKey.from_private_bytes(unb64(text.strip()))


def sign(key: Ed25519PrivateKey, payload: bytes) -> str:
    return b64(key.sign(payload))


def verify(public_key_b64: str, payload: bytes, signature_b64: str) -> bool:
    try:
        Ed25519PublicKey.from_public_bytes(unb64(public_key_b64)).verify(
            unb64(signature_b64), payload
        )
        return True
    except (InvalidSignature, ValueError):
        return False


@dataclass(frozen=True)
class SignedDocument:
    """A canonical JSON body plus a detached signature, both base64."""

    body: bytes
    signature: str

    def encode(self) -> str:
        return b64(canonical_json({"body": b64(self.body), "signature": self.signature}))

    @classmethod
    def decode(cls, text: str) -> "SignedDocument":
        outer = json.loads(unb64(text))
        return cls(body=unb64(outer["body"]), signature=outer["signature"])


def make_key_certificate(
    root: Ed25519PrivateKey,
    *,
    root_key_id: str,
    key_id: str,
    public_key: str,
    valid_from: datetime,
    valid_until: datetime,
) -> str:
    body = canonical_json(
        {
            "format": CERT_FORMAT,
            "root_key_id": root_key_id,
            "key_id": key_id,
            "algorithm": "ed25519",
            "public_key": public_key,
            "valid_from": iso(valid_from),
            "valid_until": iso(valid_until),
        }
    )
    return SignedDocument(body, sign(root, body)).encode()


def verify_key_certificate(cert: str, *, root_public_keys: dict[str, str]) -> dict | None:
    """Return the certificate body if signed by a trusted root key."""
    try:
        doc = SignedDocument.decode(cert)
        body = json.loads(doc.body)
        root = root_public_keys.get(body.get("root_key_id"))
    except (ValueError, KeyError, TypeError, AttributeError):
        return None
    if body.get("format") != CERT_FORMAT or root is None:
        return None
    return body if verify(root, doc.body, doc.signature) else None


def make_revocation_list(
    root: Ed25519PrivateKey,
    *,
    root_key_id: str,
    channel: str,
    list_version: int,
    issued_at: datetime,
    revoked_pack_versions: list[int],
    revoked_key_ids: list[str],
) -> str:
    body = canonical_json(
        {
            "format": REVOCATION_FORMAT,
            "root_key_id": root_key_id,
            "channel": channel,
            "list_version": list_version,
            "issued_at": iso(issued_at),
            "revoked_pack_versions": sorted(revoked_pack_versions),
            "revoked_key_ids": sorted(revoked_key_ids),
        }
    )
    return SignedDocument(body, sign(root, body)).encode()
