"""One test per validation rule of docs/CONTENT_POLICY.md §5 (Phase 2 acceptance)."""

import pytest

from apps.content.models import MediaAsset, Question, QuestionRevision, Sign, Ticket
from apps.content.services.importer import ImportFailed

from .conftest import make_payload

pytestmark = pytest.mark.django_db


def codes(exc: ImportFailed) -> set[str]:
    return {i.code for i in exc.issues}


def expect_rejected(run_import, payload, code):
    with pytest.raises(ImportFailed) as exc:
        run_import(payload)
    assert code in codes(exc.value), exc.value
    # All-or-nothing: nothing from the file was written.
    assert Question.objects.count() == 0
    assert MediaAsset.objects.count() == 0


def q0(payload):
    return payload["questions"][0]


def test_valid_file_imports_as_draft(run_import):
    result = run_import(make_payload())
    assert (result.questions, result.media, result.signs, result.tickets) == (2, 1, 1, 1)
    assert set(QuestionRevision.objects.values_list("status", flat=True)) == {"draft"}
    assert Ticket.objects.get().items.count() == 2
    assert Sign.objects.count() == 1


def test_synthetic_can_be_auto_published_with_separate_reviewer(run_import):
    run_import(make_payload(), publish=True)
    rev = QuestionRevision.objects.first()
    assert rev.status == "published"
    assert rev.reviewer_id != rev.author_id
    assert rev.content_hash


def test_real_content_cannot_be_auto_published(run_import):
    with pytest.raises(ImportFailed) as exc:
        run_import(make_payload(kind="in_house"), publish=True)
    assert codes(exc.value) == {"publish_not_allowed"}


def test_unsupported_format(run_import):
    p = make_payload()
    p["format"] = "other/1"
    with pytest.raises(ImportFailed) as exc:
        run_import(p)
    assert codes(exc.value) == {"format"}


def test_malformed_payload_is_rejected_cleanly(run_import):
    p = make_payload()
    del q0(p)["options"][0]["text"]
    expect_rejected(run_import, p, "malformed")


# --- Options -----------------------------------------------------------------


def test_rule_exactly_one_correct_none(run_import):
    p = make_payload()
    q0(p)["options"][0]["correct"] = False
    expect_rejected(run_import, p, "exactly_one_correct")


def test_rule_exactly_one_correct_two(run_import):
    p = make_payload()
    q0(p)["options"][1]["correct"] = True
    expect_rejected(run_import, p, "exactly_one_correct")


def test_rule_too_few_options(run_import):
    p = make_payload()
    q0(p)["options"] = q0(p)["options"][:1]
    expect_rejected(run_import, p, "options_count")


def test_rule_too_many_options(run_import):
    p = make_payload()
    extra = [
        {"correct": False, "text": {"uz_latn": f"V{i}", "uz_cyrl": f"В{i}", "ru": f"В{i}"}}
        for i in range(4)
    ]
    q0(p)["options"] += extra
    expect_rejected(run_import, p, "options_count")


def test_rule_duplicate_options(run_import):
    p = make_payload()
    q0(p)["options"][1]["text"]["ru"] = "  да "
    expect_rejected(run_import, p, "duplicate_options")


# --- Languages ---------------------------------------------------------------


@pytest.mark.parametrize("lang", ["uz_latn", "uz_cyrl", "ru"])
def test_rule_all_languages_present(run_import, lang):
    p = make_payload()
    del q0(p)["translations"][lang]
    expect_rejected(run_import, p, "language_missing")


def test_rule_languages_human_reviewed(run_import):
    p = make_payload()
    q0(p)["translations"]["ru"]["status"] = "machine_draft"
    expect_rejected(run_import, p, "translation_not_reviewed")


# --- Rule references -----------------------------------------------------------


def test_rule_reference_must_resolve(run_import):
    p = make_payload()
    q0(p)["rule_refs"][0]["clause"] = "99.9"
    expect_rejected(run_import, p, "rule_reference_unresolved")


def test_rule_reference_must_be_active(run_import):
    p = make_payload()
    q0(p)["rule_refs"][0]["version"] = "old-0"
    expect_rejected(run_import, p, "rule_reference_inactive")


# --- Source and licence ----------------------------------------------------------


def test_rule_source_present(run_import):
    p = make_payload()
    del p["source"]
    expect_rejected(run_import, p, "source_missing")


def test_rule_licence_allows_commercial_use(run_import):
    p = make_payload()
    p["source"]["license"] = "TEST-NC"
    expect_rejected(run_import, p, "license_not_commercial")


def test_rule_licence_valid_on_date(run_import):
    p = make_payload()
    p["source"]["license"] = "TEST-EXPIRED"
    expect_rejected(run_import, p, "license_not_valid")


# --- Media ---------------------------------------------------------------------


def test_rule_media_declared(run_import):
    p = make_payload()
    q0(p)["media"] = ["nope"]
    expect_rejected(run_import, p, "media_missing")


def test_rule_media_file_exists(run_import):
    p = make_payload()
    p["media"][0]["file"] = "missing.svg"
    expect_rejected(run_import, p, "media_file_missing")


def test_rule_media_path_cannot_escape_root(run_import):
    p = make_payload()
    p["media"][0]["file"] = "../../../etc/passwd"
    expect_rejected(run_import, p, "media_path_invalid")


def test_rule_media_checksum(run_import):
    p = make_payload()
    p["media"][0]["sha256"] = "0" * 64
    expect_rejected(run_import, p, "media_checksum_mismatch")


def test_rule_media_alt_text(run_import):
    p = make_payload()
    p["media"][0]["alt"]["uz_cyrl"] = " "
    expect_rejected(run_import, p, "media_alt_text_missing")


def test_rule_media_licence_present(run_import):
    p = make_payload()
    p["media"][0]["license"] = "UNKNOWN"
    expect_rejected(run_import, p, "media_license_missing")


def test_rule_media_licence_commercial(run_import):
    p = make_payload()
    p["media"][0]["license"] = "TEST-NC"
    expect_rejected(run_import, p, "media_license_not_commercial")


# --- Text lint -----------------------------------------------------------------


def test_rule_lint_length(run_import):
    p = make_payload()
    q0(p)["translations"]["ru"]["stem"] = "[SYNTHETIC] " + "а" * 700
    expect_rejected(run_import, p, "text_too_long")


def test_rule_lint_empty(run_import):
    p = make_payload()
    q0(p)["translations"]["ru"]["explanation"] = "   "
    expect_rejected(run_import, p, "text_empty")


@pytest.mark.parametrize("bad", ["\x07", "​", "‮"])
def test_rule_lint_forbidden_characters(run_import, bad):
    p = make_payload()
    q0(p)["translations"]["ru"]["explanation"] = f"Пояснение{bad}"
    expect_rejected(run_import, p, "forbidden_characters")


@pytest.mark.parametrize("bad", ["Ha <b>albatta</b>", "Ha &nbsp; yoʻq", "<script>x</script>"])
def test_rule_lint_no_html(run_import, bad):
    p = make_payload()
    q0(p)["options"][0]["text"]["uz_latn"] = bad
    expect_rejected(run_import, p, "html_not_allowed")


@pytest.mark.parametrize("bad", ["To'g'ri", "Ma`lumot", "Oʻz o‘rni"])
def test_rule_lint_uzbek_apostrophes(run_import, bad):
    p = make_payload()
    q0(p)["translations"]["uz_latn"]["explanation"] = bad
    expect_rejected(run_import, p, "uz_apostrophe")


# --- Duplicates --------------------------------------------------------------------


def test_rule_duplicate_content_hash(run_import):
    run_import(make_payload(n_questions=1))
    p = make_payload(n_questions=1)
    q0(p)["code"] = "Q-NEW"
    p["tickets"] = []
    with pytest.raises(ImportFailed) as exc:
        run_import(p)
    assert "duplicate_content" in codes(exc.value)


def test_rule_near_duplicate_is_flagged_as_warning(run_import):
    run_import(make_payload(n_questions=1))
    p = make_payload(n_questions=1)
    q = q0(p)
    q["code"] = "Q-NEW"
    q["translations"]["uz_latn"]["stem"] = q["translations"]["uz_latn"]["stem"] + "!"
    q["translations"]["ru"]["stem"] += " (вариант)"
    p["tickets"] = []
    result = run_import(p)
    assert "near_duplicate" in {w.code for w in result.warnings}


def test_duplicate_code_in_file(run_import):
    p = make_payload()
    p["questions"][1]["code"] = q0(p)["code"]
    expect_rejected(run_import, p, "duplicate_code")


# --- Synthetic marker ----------------------------------------------------------------


def test_synthetic_content_must_be_marked(run_import):
    p = make_payload()
    q0(p)["translations"]["ru"]["stem"] = "Без маркера"
    expect_rejected(run_import, p, "synthetic_marker_missing")


def test_real_content_must_not_carry_marker(run_import):
    p = make_payload(kind="in_house")
    q0(p)["translations"]["uz_latn"]["stem"] = "[SYNTHETIC] Aralash"
    expect_rejected(run_import, p, "synthetic_marker_on_real_content")


def test_unknown_topic(run_import):
    p = make_payload()
    q0(p)["topic"] = "nope"
    expect_rejected(run_import, p, "topic_missing")


def test_ticket_with_unknown_question(run_import):
    p = make_payload()
    p["tickets"][0]["questions"].append("Q-404")
    expect_rejected(run_import, p, "ticket_question_missing")


def test_reimport_creates_new_revision_not_overwrite(run_import):
    run_import(make_payload(n_questions=1), publish=True)
    p = make_payload(n_questions=1)
    q0(p)["translations"]["uz_latn"]["explanation"] = "Yangilangan izoh."
    run_import(p, publish=True)
    q = Question.objects.get()
    revs = list(q.revisions.order_by("revision_no").values_list("revision_no", "status"))
    assert revs == [(1, "superseded"), (2, "published")]
    assert q.current_published_revision.revision_no == 2


def test_duplicate_content_within_one_file(run_import):
    p = make_payload()
    second = p["questions"][1]
    for lang in ("uz_latn", "uz_cyrl", "ru"):
        second["translations"][lang]["stem"] = q0(p)["translations"][lang]["stem"]
    expect_rejected(run_import, p, "duplicate_content")
