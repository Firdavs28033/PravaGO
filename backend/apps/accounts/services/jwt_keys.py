"""Ed25519 keys for access tokens (EdDSA JWT, `kid` header for rotation).

Production/staging read the private key from the environment (secret
manager); dev and test generate a throw-away key per process.
"""

from __future__ import annotations

import base64
import json
from dataclasses import dataclass
from functools import cache

from cryptography.hazmat.primitives import serialization
from cryptography.hazmat.primitives.asymmetric.ed25519 import (
    Ed25519PrivateKey,
    Ed25519PublicKey,
)
from django.conf import settings
from django.core.exceptions import ImproperlyConfigured


@dataclass(frozen=True)
class KeySet:
    signing_kid: str
    signing_key: Ed25519PrivateKey
    verify_keys: dict[str, Ed25519PublicKey]


def _decode_pem(b64: str) -> bytes:
    return base64.b64decode(b64.encode(), validate=True)


def generate_private_pem_b64() -> str:
    pem = Ed25519PrivateKey.generate().private_bytes(
        serialization.Encoding.PEM,
        serialization.PrivateFormat.PKCS8,
        serialization.NoEncryption(),
    )
    return base64.b64encode(pem).decode()


@cache
def keyset() -> KeySet:
    raw = settings.JWT_PRIVATE_KEY_B64
    kid = settings.JWT_KEY_ID
    if not raw or not kid:
        raise ImproperlyConfigured("JWT_PRIVATE_KEY_B64 and JWT_KEY_ID must be set.")
    key = serialization.load_pem_private_key(_decode_pem(raw), password=None)
    if not isinstance(key, Ed25519PrivateKey):
        raise ImproperlyConfigured("JWT signing key must be Ed25519.")
    verify: dict[str, Ed25519PublicKey] = {kid: key.public_key()}
    # Previous public keys stay valid for verification during rotation.
    for old_kid, pem_b64 in json.loads(settings.JWT_PREVIOUS_PUBLIC_KEYS or "{}").items():
        pub = serialization.load_pem_public_key(_decode_pem(pem_b64))
        if not isinstance(pub, Ed25519PublicKey):
            raise ImproperlyConfigured(f"JWT key {old_kid} must be Ed25519.")
        verify[old_kid] = pub
    return KeySet(kid, key, verify)
