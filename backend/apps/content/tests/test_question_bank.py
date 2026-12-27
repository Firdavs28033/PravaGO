"""Partner bank conversion and draft import. All questions here are made up."""

import json
from datetime import date

import pytest
from django.core.exceptions import ValidationError
from django.core.management import call_command

from apps.content.models import MediaAsset, Question, QuestionRevision, Source, Ticket
from apps.content.services import workflow
from apps.content.services.importer import ImportFailed
from apps.content.services.question_bank import BankError, convert, normalize_uz

from .conftest import make_payload

HOST = "partner.example"
NAME = {"uz_latn": "B", "uz_cyrl": "Б", "ru": "Б"}
PROFILE = {
    "code_prefix": "QB",
    "source_host": HOST,
    "licenses": [
        {
            "code": "PARTNER-1",
            "allows_commercial_use": True,
            "allows_modification": True,
            "valid_from": "2026-01-01",
        }
    ],
    "source": {
        "kind": "partner",
        "name": "Partner",
        "license": "PARTNER-1",
        "contact": "Telegram",
        "agreement_ref": "docs/x.md",
    },
    "categories": [{"slug": "b", "name": NAME}],
    "topics": [{"slug": "signs", "category": "b", "name": NAME}],
    "rule_documents": [
        {
            "code": "R",
            "title": "Rules",
            "versions": [
                {
                    "label": "v1",
                    "effective_from": "2026-01-01",
                    "status": "active",
                    "clauses": [{"ref": "7", "lang": "uz_latn", "text": "Qoida."}],
                }
            ],
        }
    ],
}


def bank():
    return [
        {
            "id": 1,
            "ticket": 1,
            "number": 2,
            "question": "Uydirma belgi nimani ko‘rsatadi?",
            "options": {"A": "Chorrahani.", "B": "Yo'lni.", "C": None},
            "correct_answer": "B",
            "explanation": "Ma’nosi: yo‘l.",
            "image": "images/a.webp",
            "source_url": f"https://{HOST}/t/1/2/",
        },
        {
            "id": 2,
            "ticket": 1,
            "number": 1,
            "question": "Ikkinchi uydirma savol?",
            "options": {"A": "Ha, tahrirlangan.", "B": "Yo‘q."},
            "correct_answer": "A",
            "explanation": "Bizda tahrirlangan izoh.",
            "image": None,
            "source_url": f"https://{HOST}/t/1/1/",
        },
    ]


def row(qid, stem, a, b, note):
    return {
        "id": qid, "savol": stem, "savol_ru": "Вопрос?", "javob_a": a, "javob_a_ru": "Один.",
        "javob_b": b, "javob_b_ru": "Два.", "izoh": note, "izoh_ru": "Пояснение.",
    }  # fmt: skip


ORIGINALS = {
    1: row(1, "Uydirma belgi nimani körsatadi?", "Çorrahani.", "Yölni.", "Ma'nosi: yöl."),
    2: row(2, "Ikkinçi uydirma savol?", "Ha.", "Yöq.", "Eski izoh."),
}
ENRICHMENT = {
    1: {
        "topic": "signs",
        "rule_refs": [{"document": "R", "version": "v1", "clause": "7"}],
        "rules_check": {"result": "confirmed", "note": ""},
    },
    2: {"topic": "signs", "rules_check": {"result": "conflict", "note": "7-band"}},
}


def webp(width, height, kind=b"VP8L"):
    """The header of a WebP file: all the converter reads."""
    if kind == b"VP8X":
        body = bytes(4) + (width - 1).to_bytes(3, "little") + (height - 1).to_bytes(3, "little")
    elif kind == b"VP8L":
        body = b"\x2f" + ((height - 1) << 14 | (width - 1)).to_bytes(4, "little") + bytes(5)
    else:
        body = bytes(3) + b"\x9d\x01\x2a"
        body += width.to_bytes(2, "little") + height.to_bytes(2, "little")
    chunk = kind + len(body).to_bytes(4, "little") + body
    return b"RIFF" + (len(chunk) + 4).to_bytes(4, "little") + b"WEBP" + chunk


@pytest.fixture
def src(tmp_path):
    (tmp_path / "images").mkdir()
    (tmp_path / "images/a.webp").write_bytes(webp(960, 540))
    return tmp_path


def run(src, media_root, questions=None, **kw):
    args = {"originals": ORIGINALS, "enrichment": ENRICHMENT, "profile": PROFILE} | kw
    return convert(questions or bank(), media_root=src, out_root=media_root, **args)


@pytest.mark.parametrize(
    ("raw", "fixed"),
    [
        ("yo‘l o'ng g`ildirak", "yoʻl oʻng gʻildirak"),
        ("mas’ul ta'sir", "masʼul taʼsir"),
        ("Yo‘", "Yoʻ"),
        ("belgi ’tor yo‘l’ deydi, 'c' ham", "belgi “tor yoʻl” deydi, “c” ham"),
        ("’A’da emas", "“A”da emas"),
        ("“Yo‘l” 5  m", "“Yoʻl” 5 m"),
    ],
)
def test_normalize_uz(raw, fixed):
    assert normalize_uz(raw) == fixed


def test_russian_is_kept_only_where_the_uzbek_was_not_edited(src, media_root):
    payload, todo = run(src, media_root)
    first, second = payload["questions"]
    assert first["translations"]["ru"]["stem"] == "Вопрос?"
    assert first["translations"]["ru"]["explanation"] == "Пояснение."
    assert [o["text"]["ru"] for o in first["options"]] == ["Один.", "Два."]
    assert second["translations"]["ru"]["explanation"] == ""
    assert [o["text"]["ru"] for o in second["options"]] == ["", ""]
    assert todo["russian_incomplete"] == 1
    assert todo["rules_conflict"] == 1


@pytest.mark.parametrize("kind", [b"VP8L", b"VP8 ", b"VP8X"])
def test_image_size_is_read_and_ticket_order_kept(src, media_root, kind):
    (src / "images/a.webp").write_bytes(webp(960, 540, kind))
    payload, _ = run(src, media_root)
    m = payload["media"][0]
    assert (m["width"], m["height"]) == (960, 540)
    assert (media_root / "images/a.webp").stat().st_size == m["bytes"]
    assert payload["tickets"][0]["questions"] == ["QB-00002", "QB-00001"]


@pytest.mark.parametrize(
    ("change", "match"),
    [
        ({"source_url": "https://other.example/1"}, "not from"),
        ({"correct_answer": "C"}, "correct answer"),
        ({"image": "../secret.webp"}, "no such .webp"),
        ({"id": 9}, "no topic"),
    ],
)
def test_bad_items_are_refused(src, media_root, change, match):
    with pytest.raises(BankError, match=match):
        run(src, media_root, [bank()[0] | change])


@pytest.mark.parametrize(
    ("data", "match"),
    [(webp(1920, 1080), "1920 px wide"), (b"<svg/>", "not a WebP"), (b"", "not a WebP")],
)
def test_oversized_and_foreign_images_are_refused(src, media_root, data, match):
    (src / "images/a.webp").write_bytes(data)
    with pytest.raises(BankError, match=match):
        run(src, media_root)


@pytest.mark.django_db
def test_converted_bank_needs_draft_mode(src, media_root, run_import):
    payload, _ = run(src, media_root)
    with pytest.raises(ImportFailed):
        run_import(payload)
    assert Question.objects.count() == 0
    result = run_import(payload, drafts=True)
    assert result.questions == 2
    assert {w.code for w in result.warnings} == {
        "translation_not_reviewed", "media_alt_text_missing", "text_empty",
    }  # fmt: skip
    revs = {r.question.public_code: r for r in QuestionRevision.objects.all()}
    assert {r.status for r in revs.values()} == {"draft"}
    assert revs["QB-00001"].rules_check == "confirmed"
    assert revs["QB-00002"].rules_check_note == "7-band"
    assert revs["QB-00001"].rule_clauses.get().clause_ref == "7"
    assert Source.objects.get().agreement_ref == "docs/x.md"
    assert Ticket.objects.get().status == "draft"


@pytest.mark.django_db
def test_draft_mode_still_rejects_real_errors_and_publishing(run_import):
    p = make_payload(kind="partner")
    p["questions"][0]["options"][0]["correct"] = False
    with pytest.raises(ImportFailed):
        run_import(p, drafts=True)
    p = make_payload()
    p["questions"][0]["rules_check"] = {"result": "fine"}
    with pytest.raises(ImportFailed, match="rules_check"):
        run_import(p, drafts=True)
    with pytest.raises(ImportFailed, match="cannot be published"):
        run_import(make_payload(), drafts=True, publish=True)
    assert Question.objects.count() == 0


@pytest.fixture
def complete_draft(run_import):
    """A finished item, one defect away from being refused."""
    run_import(make_payload(kind="partner", n_questions=1))
    return QuestionRevision.objects.get()


def _refused(rev, match):
    with pytest.raises(ValidationError, match=match):
        workflow.submit_for_review(rev)
    rev.refresh_from_db()
    assert rev.status == "draft"


@pytest.mark.django_db
def test_complete_item_can_be_submitted(complete_draft):
    assert workflow.submit_for_review(complete_draft).status == "in_review"


@pytest.mark.django_db
def test_gate_refuses_missing_alt_text(complete_draft):
    MediaAsset.objects.update(alt_text_ru="")
    _refused(complete_draft, "alt text missing")


@pytest.mark.django_db
def test_gate_refuses_empty_text(complete_draft):
    t = complete_draft.translations.get(lang="ru")
    t.explanation = ""
    t.save()
    _refused(complete_draft, "ru explanation: text_empty")


@pytest.mark.django_db
def test_gate_refuses_long_option(complete_draft):
    ot = complete_draft.options.first().translations.get(lang="ru")
    ot.text = "а" * 301
    ot.save()
    _refused(complete_draft, "ru option 1: text_too_long")


@pytest.mark.django_db
def test_gate_refuses_expired_licence(complete_draft):
    lic = complete_draft.question.source.license
    lic.valid_until = date(2020, 1, 1)
    lic.save()
    _refused(complete_draft, "not valid")


@pytest.mark.django_db
def test_gate_refuses_conflict_with_the_rules(complete_draft):
    complete_draft.rules_check = "conflict"
    complete_draft.rules_check_note = "7-band"
    complete_draft.save()
    _refused(complete_draft, "7-band")


@pytest.mark.django_db
def test_commands_convert_and_import(src, tmp_path):
    raw = tmp_path / "raw"
    raw.mkdir()
    (raw / "1.json").write_text(json.dumps(list(ORIGINALS.values())))
    for name, value in (("bank", bank()), ("enr", ENRICHMENT), ("profile", PROFILE)):
        (tmp_path / f"{name}.json").write_text(json.dumps(value))
    out = tmp_path / "out"
    call_command(
        "convert_question_bank", str(tmp_path / "bank.json"), originals=str(raw),
        enrichment=str(tmp_path / "enr.json"), profile=str(tmp_path / "profile.json"),
        media_root=str(src), out_dir=str(out),
    )  # fmt: skip
    call_command("import_content", str(out / "questions.json"), drafts=True)
    assert Question.objects.count() == 2
    assert QuestionRevision.objects.first().author.username == "content-importer"


@pytest.mark.django_db
def test_same_text_with_another_picture_is_not_a_duplicate(src, media_root, run_import):
    (src / "images/b.webp").write_bytes(webp(64, 36))
    first = bank()[0]
    twin = first | {"id": 3, "number": 3}
    kw = {"enrichment": ENRICHMENT | {3: {"topic": "signs"}}}
    payload, _ = run(src, media_root, [first, twin | {"image": "images/b.webp"}], **kw)
    # The hash needs all three languages.
    payload["questions"][1]["translations"]["ru"] = payload["questions"][0]["translations"]["ru"]
    payload["questions"][1]["options"] = payload["questions"][0]["options"]
    assert run_import(payload, drafts=True).questions == 2
    payload["questions"][1]["media"] = payload["questions"][0]["media"]
    with pytest.raises(ImportFailed, match="identical"):
        run_import(payload, drafts=True)
