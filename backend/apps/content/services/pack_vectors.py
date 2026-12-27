"""Shared verifier test vectors for the backend and the mobile app.

`build_vectors()` is deterministic (fixed Ed25519 seeds, fixed timestamps), so
the committed file `mobile/test/fixtures/pack_vectors.json` can be checked
for drift by a backend test, and the Dart PackVerifier must reach the same
verdict as the Python reference verifier for every case.

    python manage.py make_pack_vectors --out ../mobile/test/fixtures/pack_vectors.json
"""

import hashlib
import json
from datetime import UTC, datetime, timedelta

from cryptography.hazmat.primitives.asymmetric.ed25519 import Ed25519PrivateKey

from . import signing
from .pack_verifier import parse_revocation_list, verify_pack

T0 = datetime(2026, 12, 1, tzinfo=UTC)


def _key(label: str) -> Ed25519PrivateKey:
    return Ed25519PrivateKey.from_private_bytes(hashlib.sha256(label.encode()).digest())


def _manifest(pk, cert, *, pack: bytes, **over) -> tuple[bytes, str]:
    m = {
        "format": "pravago-content-pack/1",
        "channel": "dev",
        "pack_version": 5,
        "schema_version": 4,
        "kb_version": 0,
        "languages": ["uz_latn", "uz_cyrl", "ru"],
        "sha256": hashlib.sha256(pack).hexdigest(),
        "size_bytes": len(pack),
        "url": "dev/5.sqlite",
        "minimum_app_version": "0.1.0",
        "issued_at": signing.iso(T0),
        "expires_at": signing.iso(T0 + timedelta(days=90)),
        "contains_synthetic": True,
        "contains_unreviewed": False,
        "signing_key_id": "cpk-vec-1",
        "key_certificate": cert,
    }
    m.update(over)
    body = signing.canonical_json(m)
    return body, signing.sign(pk, body)


def build_vectors() -> dict:
    root, other_root, pk, rogue = (
        _key("vec-root"),
        _key("vec-other-root"),
        _key("vec-pack"),
        _key("vec-rogue"),
    )
    roots = {"root-vec": signing.public_b64(root)}
    cert = signing.make_key_certificate(
        root,
        root_key_id="root-vec",
        key_id="cpk-vec-1",
        public_key=signing.public_b64(pk),
        valid_from=T0 - timedelta(days=30),
        valid_until=T0 + timedelta(days=365),
    )
    foreign_cert = signing.make_key_certificate(
        other_root,
        root_key_id="root-vec",
        key_id="cpk-vec-1",
        public_key=signing.public_b64(pk),
        valid_from=T0 - timedelta(days=30),
        valid_until=T0 + timedelta(days=365),
    )
    pack = "[SYNTHETIC] pack bytes for verifier vectors ✓".encode()
    good, sig = _manifest(pk, cert, pack=pack)
    tampered = bytearray(pack)
    tampered[3] ^= 0x01

    def rl(**kw):
        args = {
            "root_key_id": "root-vec",
            "channel": "dev",
            "list_version": 2,
            "issued_at": T0,
            "revoked_pack_versions": [],
            "revoked_key_ids": [],
        }
        args.update(kw)
        signer = args.pop("signer", root)
        return signing.make_revocation_list(signer, **args)

    base = {
        "manifest": good,
        "signature": sig,
        "pack": pack,
        "channel": "dev",
        "allow_synthetic": True,
        "allow_unreviewed": True,
        "app_version": "0.1.0+1",
        "highest_accepted_version": 0,
        "revocation_list": None,
        "min_list_version": 0,
        "now": T0 + timedelta(days=1),
    }
    cases = {
        "valid": {},
        "same_version_again": {"highest_accepted_version": 5},
        "expired_flagged": {"now": T0 + timedelta(days=91)},
        "tampered_pack_one_byte": {"pack": bytes(tampered)},
        "rollback_lower_version": {"highest_accepted_version": 6},
        "wrong_channel": {"channel": "production"},
        "synthetic_not_allowed": {"allow_synthetic": False},
        "app_too_old": {"app_version": "0.0.9+3"},
        "revoked_key": {"revocation_list": rl(revoked_key_ids=["cpk-vec-1"])},
        "revoked_pack": {"revocation_list": rl(revoked_pack_versions=[5])},
        "revocation_list_forged_is_ignored": {
            "revocation_list": rl(revoked_pack_versions=[5], signer=rogue)
        },
        "revocation_list_stale_is_ignored": {
            "revocation_list": rl(revoked_pack_versions=[5]),
            "min_list_version": 3,
        },
        "revocation_list_other_channel_is_ignored": {
            "revocation_list": rl(revoked_pack_versions=[5], channel="staging")
        },
        "bad_signature": {"signature": signing.sign(rogue, good)},
        "untrusted_certificate": {
            "manifest": _manifest(pk, foreign_cert, pack=pack)[0],
            "signature": _manifest(pk, foreign_cert, pack=pack)[1],
        },
        "signed_by_uncertified_key": {
            "manifest": good,
            "signature": signing.sign(rogue, good),
        },
        "manifest_edited_after_signing": {
            "manifest": good.replace(b'"contains_synthetic":true', b'"contains_synthetic":false'),
        },
        "certificate_expired_at_issue": {
            "manifest": _manifest(
                pk, cert, pack=pack, issued_at=signing.iso(T0 + timedelta(days=400))
            )[0],
            "signature": _manifest(
                pk, cert, pack=pack, issued_at=signing.iso(T0 + timedelta(days=400))
            )[1],
        },
        "unsupported_schema": {
            "manifest": _manifest(pk, cert, pack=pack, schema_version=99)[0],
            "signature": _manifest(pk, cert, pack=pack, schema_version=99)[1],
        },
        "unreviewed_allowed": {
            "manifest": _manifest(pk, cert, pack=pack, contains_unreviewed=True)[0],
            "signature": _manifest(pk, cert, pack=pack, contains_unreviewed=True)[1],
        },
        "unreviewed_not_allowed": {
            "manifest": _manifest(pk, cert, pack=pack, contains_unreviewed=True)[0],
            "signature": _manifest(pk, cert, pack=pack, contains_unreviewed=True)[1],
            "allow_unreviewed": False,
        },
        "malformed_manifest": {"manifest": b"not json"},
    }
    out = []
    for name, over in cases.items():
        c = {**base, **over}
        revocations = None
        if c["revocation_list"]:
            revocations = parse_revocation_list(
                c["revocation_list"],
                channel=c["channel"],
                root_public_keys=roots,
                min_list_version=c["min_list_version"],
            )
        v = verify_pack(
            manifest_bytes=c["manifest"],
            signature=c["signature"],
            pack_bytes=c["pack"],
            root_public_keys=roots,
            channel=c["channel"],
            allow_synthetic=c["allow_synthetic"],
            allow_unreviewed=c["allow_unreviewed"],
            app_version=c["app_version"],
            highest_accepted_version=c["highest_accepted_version"],
            revocations=revocations,
            now=c["now"],
        )
        out.append(
            {
                "name": name,
                "manifest_b64": signing.b64(c["manifest"]),
                "signature": c["signature"],
                "pack_b64": signing.b64(c["pack"]),
                "channel": c["channel"],
                "allow_synthetic": c["allow_synthetic"],
                "allow_unreviewed": c["allow_unreviewed"],
                "app_version": c["app_version"],
                "highest_accepted_version": c["highest_accepted_version"],
                "revocation_list": c["revocation_list"],
                "min_list_version": c["min_list_version"],
                "now": signing.iso(c["now"]),
                "expected": {"accepted": v.accepted, "reason": v.reason, "expired": v.expired},
            }
        )
    return {
        "format": "pravago-pack-vectors/1",
        "root_public_keys": roots,
        "cases": out,
    }


def dumps(vectors: dict) -> str:
    return json.dumps(vectors, ensure_ascii=False, indent=1, sort_keys=True) + "\n"
