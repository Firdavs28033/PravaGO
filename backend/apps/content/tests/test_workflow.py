"""Revision immutability and editorial workflow (Phase 2 acceptance)."""

import pytest
from django.core.exceptions import PermissionDenied, ValidationError
from django.db import IntegrityError, connection, transaction

from apps.content.models import (
    AnswerOption,
    AnswerOptionTranslation,
    Question,
    QuestionRevision,
    QuestionTranslation,
    RevisionImmutableError,
)
from apps.content.services import workflow

from .conftest import make_payload

pytestmark = pytest.mark.django_db


@pytest.fixture
def published(run_import):
    run_import(make_payload(n_questions=1), publish=True)
    return QuestionRevision.objects.get()


@pytest.fixture
def draft(run_import, users):
    run_import(make_payload(n_questions=1))
    rev = QuestionRevision.objects.get()
    author, _ = users
    QuestionRevision.objects.filter(pk=rev.pk).update(author=author)
    rev.refresh_from_db()
    return rev


def test_published_revision_cannot_be_edited_via_orm(published):
    published.difficulty = 5
    with pytest.raises(RevisionImmutableError):
        published.save()


def test_published_children_cannot_be_edited_via_orm(published):
    t = published.translations.get(lang="ru")
    t.stem = "[SYNTHETIC] changed"
    with pytest.raises(RevisionImmutableError):
        t.save()
    opt = published.options.first()
    with pytest.raises(RevisionImmutableError):
        opt.delete()
    with pytest.raises(RevisionImmutableError):
        AnswerOption.objects.create(revision=published, position=9, is_correct=False)


def _raw(sql, params):
    with transaction.atomic(), connection.cursor() as cur:
        cur.execute(sql, params)


def test_db_trigger_blocks_bulk_update_of_published_revision(published):
    # queryset.update() bypasses save(); the PostgreSQL trigger still refuses it.
    with pytest.raises(Exception, match="immutable"), transaction.atomic():
        QuestionRevision.objects.filter(pk=published.pk).update(difficulty=5)


@pytest.mark.parametrize(
    ("sql", "kind"),
    [
        ("UPDATE content_questiontranslation SET stem = 'x' WHERE revision_id = %s", "child"),
        ("DELETE FROM content_answeroption WHERE revision_id = %s", "child"),
        ("DELETE FROM content_questionrevision WHERE id = %s", "revision"),
        ("UPDATE content_questionrevision SET status = 'draft' WHERE id = %s", "revision"),
    ],
)
def test_db_trigger_blocks_raw_sql(published, sql, kind):
    with pytest.raises(Exception):  # noqa: B017 - psycopg raises RaiseException/IntegrityError
        _raw(sql, [published.pk])
    published.refresh_from_db()
    assert published.status == "published"
    assert published.translations.get(lang="ru").stem.startswith("[SYNTHETIC]")


def test_db_trigger_requires_exactly_one_correct_when_leaving_draft(draft):
    AnswerOption.objects.filter(revision=draft).update(is_correct=False)
    with pytest.raises(Exception, match="exactly one correct"), transaction.atomic():
        QuestionRevision.objects.filter(pk=draft.pk).update(status="in_review")


def test_editing_published_question_creates_new_revision(published, users):
    author, _ = users
    old_stem = published.translations.get(lang="uz_latn").stem
    draft = workflow.new_revision(published, author=author, change_note="fix typo")
    assert draft.revision_no == 2 and draft.is_draft
    t = draft.translations.get(lang="uz_latn")
    t.stem = old_stem + " (tuzatildi)"
    t.save()  # allowed: draft
    # The published revision is untouched and still current until the new one is published.
    published.refresh_from_db()
    assert published.translations.get(lang="uz_latn").stem == old_stem
    assert Question.objects.get().current_published_revision_id == published.pk
    # Copied in full.
    assert draft.options.count() == published.options.count()
    assert AnswerOptionTranslation.objects.filter(option__revision=draft).count() == 6
    assert set(draft.rule_clauses.all()) == set(published.rule_clauses.all())
    assert draft.media.count() == published.media.count()


def test_full_workflow_supersedes_previous(published, users):
    author, reviewer = users
    draft = workflow.new_revision(published, author=author, change_note="update")
    t = draft.translations.get(lang="ru")
    t.explanation = "Новое пояснение."
    t.save()
    workflow.submit_for_review(draft)
    workflow.approve(draft, reviewer)
    workflow.publish(draft)
    published.refresh_from_db()
    q = Question.objects.get()
    assert published.status == "superseded"
    assert q.current_published_revision_id == draft.pk
    assert q.status == "published"
    # The superseded revision keeps its original text for historical attempts.
    assert published.translations.get(lang="ru").explanation == "Синтетическое пояснение."


def test_reviewer_must_differ_from_author(draft, users):
    author, reviewer = users
    workflow.submit_for_review(draft)
    with pytest.raises(PermissionDenied):
        workflow.approve(draft, author)
    workflow.approve(draft, reviewer)
    assert draft.status == "approved"


def test_db_constraint_reviewer_not_author(draft, users):
    author, _ = users
    with pytest.raises(IntegrityError), transaction.atomic():
        QuestionRevision.objects.filter(pk=draft.pk).update(reviewer=author)


def test_workflow_order_is_enforced(draft, users):
    _, reviewer = users
    with pytest.raises(ValidationError):
        workflow.publish(draft)
    with pytest.raises(ValidationError):
        workflow.approve(draft, reviewer)


def test_submit_requires_reviewed_translations(draft):
    QuestionTranslation.objects.filter(revision=draft, lang="ru").update(
        translation_status="machine_draft"
    )
    with pytest.raises(ValidationError):
        workflow.submit_for_review(draft)
    draft.refresh_from_db()
    assert draft.status == "draft"


def test_submit_fixes_content_hash(draft):
    QuestionRevision.objects.filter(pk=draft.pk).update(content_hash="")
    draft.refresh_from_db()
    workflow.submit_for_review(draft)
    draft.refresh_from_db()
    assert len(draft.content_hash) == 64


def test_revisions_cannot_be_deleted_while_referenced(published):
    with pytest.raises(Exception), transaction.atomic():  # noqa: B017 - ProtectedError/trigger
        published.delete()


def test_archive(published):
    workflow.archive(published.question)
    assert Question.objects.get().status == "archived"
