"""Rules import, knowledge-base builds and retrieval. All rules here are [SYNTHETIC]."""

import pytest
from django.core.exceptions import ValidationError
from django.core.management import CommandError, call_command

from apps.audit.models import AuditEvent
from apps.content.models import QuestionRevision, RuleDocumentVersion
from apps.knowledge.models import KnowledgeBase, KnowledgeChunk
from apps.knowledge.services import kb, rules_import
from apps.knowledge.services import text as T

pytestmark = pytest.mark.django_db
S = RuleDocumentVersion.Status


def payload(label="v1", clauses=None, code="SYN-KB", **version):
    clauses = clauses or [
        ("1", "uz_latn", "[SYNTHETIC] Chorrahada oʻng tomondagi transportga yoʻl beriladi."),
        ("2", "uz_latn", "[SYNTHETIC] Koʻprik ustida toʻxtash taqiqlanadi."),
        ("2", "ru", "[SYNTHETIC] На мосту остановка запрещена."),
    ]
    return {
        "format": rules_import.FORMAT,
        "document": {"code": code, "title": "[SYNTHETIC]"},
        "version": {
            "label": label,
            "effective_from": "2026-01-01",
            "source_url": "https://example.invalid/rules",
            "official_publication_ref": "SYN",
            **version,
        },
        "clauses": [{"ref": r, "lang": lang, "text": t} for r, lang, t in clauses],
    }


def load(**kw):
    ver = rules_import.import_rules(payload(**kw))
    affected = rules_import.activate(ver, actor=None)
    return ver, affected


def test_parse_numbered_text_keeps_every_clause_and_continuation():
    text = """Muqaddima
1-bob. Umumiy qoidalar
1. Birinchi band matni.
davomi shu yerda.
20¹. Ustki indeksli band.
2.1. Kichik band.
"""
    got = rules_import.parse_rules_text(text, "uz_latn")
    assert [(c["ref"], c["text"]) for c in got] == [
        ("1", "Birinchi band matni.\ndavomi shu yerda."),
        ("20¹", "Ustki indeksli band."),
        ("2.1", "Kichik band."),
    ]


def test_import_reports_every_problem_and_writes_nothing():
    bad = payload(
        clauses=[
            ("x", "uz_latn", "a"),
            ("1", "en", "b"),
            ("2", "ru", ""),
            ("3", "ru", "<b>c</b>"),
            ("4", "ru", "d"),
            ("4", "ru", "e"),
        ]
    )
    with pytest.raises(rules_import.RulesImportError) as e:
        rules_import.import_rules(bad)
    assert len(e.value.errors) == 5
    assert not RuleDocumentVersion.objects.exists()


def test_imported_rules_are_not_searchable_until_activated():
    rules_import.import_rules(payload())
    with pytest.raises(kb.KnowledgeBaseError):
        kb.build()
    assert kb.active() is None


def test_activation_needs_an_official_source():
    ver = rules_import.import_rules(payload(source_url=""))
    with pytest.raises(ValidationError):
        rules_import.activate(ver, actor=None)


def test_active_version_cannot_be_changed_by_an_import():
    load()
    with pytest.raises(rules_import.RulesImportError):
        rules_import.import_rules(payload())


def test_new_version_supersedes_old_and_lists_questions_with_changed_clauses(content):
    clause = RuleDocumentVersion.objects.get(status=S.ACTIVE).clauses.first()
    same = payload(code="SYN-RULES", label="dev-2", clauses=[("1.1", "uz_latn", clause.text)])
    assert rules_import.activate(rules_import.import_rules(same), actor=None) == []
    # The questions point at dev-1; activating dev-2 superseded it.
    assert not RuleDocumentVersion.objects.filter(version_label="dev-1", status=S.ACTIVE).exists()
    assert AuditEvent.objects.filter(action="knowledge.rules_activated").count() == 1


def test_changed_clause_text_flags_its_questions(content):
    changed = payload(code="SYN-RULES", label="dev-2", clauses=[("1.1", "uz_latn", "Yangi.")])
    codes = rules_import.activate(rules_import.import_rules(changed), actor=None)
    assert codes == ["Q-001", "Q-002", "Q-003"]


def test_unchanged_corpus_keeps_the_version_and_a_change_bumps_it():
    load()
    first, created = kb.build()
    assert created and first.version == 1 and first.chunk_count == 3
    again, created = kb.build()
    assert not created and again.version == 1
    load(label="v2", clauses=[("1", "uz_latn", "[SYNTHETIC] Yangi matn.")])
    second, created = kb.build()
    assert created and second.version == 2
    assert KnowledgeBase.objects.filter(status="active").get() == second
    assert set(KnowledgeChunk.objects.values_list("kb_id", flat=True)) == {2}


def test_synthetic_rules_are_refused_outside_development(settings):
    load()
    settings.ALLOW_SYNTHETIC_CONTENT = False
    with pytest.raises(kb.KnowledgeBaseError):
        kb.build()
    # Even an index that already exists is not used.
    settings.ALLOW_SYNTHETIC_CONTENT = True
    kb.build()
    settings.ALLOW_SYNTHETIC_CONTENT = False
    assert kb.active() is None


@pytest.mark.parametrize(
    "query,lang",
    [
        ("koʻprikda toʻxtash", "uz_latn"),
        ("ko'prikda to'xtash", "uz_latn"),
        ("koprikda toxtash", "uz_latn"),
        ("Кўприкда тўхташ", "uz_latn"),  # Cyrillic typed in the Latin interface
        ("остановка на мосту", "ru"),
    ],
)
def test_search_ignores_script_apostrophes_and_suffixes(query, lang):
    load()
    base, _ = kb.build()
    hits = kb.search(base, query, lang)
    assert hits[0].clause == "2" and hits[0].confidence == 1.0
    assert hits[0].document == "SYN-KB" and hits[0].version_label == "v1"


def test_search_is_low_confidence_or_empty_for_other_subjects():
    load()
    base, _ = kb.build()
    assert all(h.confidence < 0.5 for h in kb.search(base, "palov retsepti va guruch", "uz_latn"))
    assert kb.search(base, "?! …", "uz_latn") == []
    assert kb.search(base, "& | ! :* '", "uz_latn") == []  # no tsquery injection


def test_linked_evidence_follows_the_clause_into_the_version_in_force(content):
    new = payload(code="SYN-RULES", label="dev-2", clauses=[("1.1", "uz_latn", "Yangi qoida.")])
    rules_import.activate(rules_import.import_rules(new), actor=None)
    base, _ = kb.build()
    rev = QuestionRevision.objects.get(pk=content[0]["revision_id"])
    [e] = kb.linked_evidence(base, rev, "uz_latn")
    assert (e.clause, e.version_label, e.text) == ("1.1", "dev-2", "Yangi qoida.")
    assert kb.linked_evidence(base, rev, "ru") == []


def test_long_clauses_are_split_without_losing_words():
    text = " ".join(f"Gap {i} tugadi." for i in range(400)) + " " + "a" * 3000
    parts = kb.split_text(text)
    assert max(map(len, parts)) <= kb.MAX_CHUNK
    assert "".join(parts).replace(" ", "") == text.replace(" ", "")


def test_stems_join_inflected_forms():
    assert T.query_stems("Chorrahalarda", "uz_latn") == T.query_stems("чорраҳада", "uz_cyrl")


def test_commands(tmp_path):
    src = tmp_path / "rules.txt"
    src.write_text("1. [SYNTHETIC] Birinchi.\n2. [SYNTHETIC] Ikkinchi.\n", encoding="utf-8")
    call_command(
        "import_rules", str(src), "--lang=uz_latn", "--code=SYN-T", "--label=t1",
        "--effective-from=2026-01-01", "--source-url=https://example.invalid/t",
        "--publication=SYN",
    )  # fmt: skip
    ver = RuleDocumentVersion.objects.get(version_label="t1")
    assert ver.status == S.DRAFT and ver.clauses.count() == 2
    call_command("build_knowledge_base", f"--activate={ver.pk}")
    assert kb.active().chunk_count == 2
    with pytest.raises(CommandError):
        call_command("build_knowledge_base", f"--activate={ver.pk}")
