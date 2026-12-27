"""The committed mobile test vectors match the Python reference verifier."""

from pathlib import Path

from apps.content.services.pack_vectors import build_vectors, dumps

VECTORS = Path(__file__).resolve().parents[4] / "mobile/test/fixtures/pack_vectors.json"

EXPECTED = {
    "valid": (True, None),
    "same_version_again": (True, None),
    "expired_flagged": (True, None),
    "tampered_pack_one_byte": (False, "hash_mismatch"),
    "rollback_lower_version": (False, "rollback"),
    "wrong_channel": (False, "wrong_channel"),
    "synthetic_not_allowed": (False, "synthetic_not_allowed"),
    "app_too_old": (False, "app_too_old"),
    "revoked_key": (False, "key_revoked"),
    "revoked_pack": (False, "pack_revoked"),
    "revocation_list_forged_is_ignored": (True, None),
    "revocation_list_stale_is_ignored": (True, None),
    "revocation_list_other_channel_is_ignored": (True, None),
    "bad_signature": (False, "bad_signature"),
    "untrusted_certificate": (False, "bad_certificate"),
    "signed_by_uncertified_key": (False, "bad_signature"),
    "manifest_edited_after_signing": (False, "bad_signature"),
    "certificate_expired_at_issue": (False, "certificate_expired"),
    "unsupported_schema": (False, "unsupported_schema"),
    "unreviewed_allowed": (True, None),
    "unreviewed_not_allowed": (False, "unreviewed_not_allowed"),
    "malformed_manifest": (False, "malformed"),
}


def test_vectors_have_expected_verdicts():
    cases = {c["name"]: c["expected"] for c in build_vectors()["cases"]}
    assert set(cases) == set(EXPECTED)
    for name, (accepted, reason) in EXPECTED.items():
        assert (cases[name]["accepted"], cases[name]["reason"]) == (accepted, reason), name
    assert cases["expired_flagged"]["expired"] is True
    assert cases["valid"]["expired"] is False


def test_committed_vectors_are_up_to_date():
    assert VECTORS.read_text(encoding="utf-8") == dumps(build_vectors()), (
        "Regenerate with: python manage.py make_pack_vectors "
        "--out ../mobile/test/fixtures/pack_vectors.json"
    )
