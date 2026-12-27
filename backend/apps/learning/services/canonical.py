"""Canonical JSON and payload hashing shared with the app (sync_vectors.json)."""

import hashlib
import json


def canonical_json(value) -> bytes:
    return json.dumps(value, sort_keys=True, separators=(",", ":"), ensure_ascii=False).encode()


def payload_sha256(payload) -> str:
    return hashlib.sha256(canonical_json(payload)).hexdigest()
