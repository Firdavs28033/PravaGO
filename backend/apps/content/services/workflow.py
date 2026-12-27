"""Editorial workflow: draft -> in_review -> approved -> published (-> superseded).

Corrections to a non-draft revision always go through `new_revision`, which
copies the content into a fresh draft; the old revision stays untouched so
historical attempts keep resolving to exactly what the learner saw.
"""

from django.core.exceptions import PermissionDenied, ValidationError
from django.db import transaction
from django.utils import timezone

from ..models import (
    LANGS,
    AnswerOption,
    AnswerOptionTranslation,
    Question,
    QuestionRevision,
    QuestionTranslation,
    RevisionMedia,
)
from . import text as T
from .validation import validate_license

R = QuestionRevision.Status


def revision_payload(rev: QuestionRevision) -> tuple[dict, list[dict]]:
    stems = {t.lang: t.stem for t in rev.translations.all()}
    options = [
        {"correct": o.is_correct, "text": {t.lang: t.text for t in o.translations.all()}}
        for o in rev.options.all()
    ]
    return stems, options


def check_publishable(rev: QuestionRevision) -> None:
    options = list(rev.options.all())
    if not 2 <= len(options) <= 5 or sum(o.is_correct for o in options) != 1:
        raise ValidationError("Revision needs 2-5 options and exactly one correct option.")
    trs = {t.lang: t for t in rev.translations.all()}
    missing = [lang for lang in LANGS if lang not in trs]
    if missing:
        raise ValidationError(f"Missing translations: {missing}")
    unreviewed = [lang for lang, t in trs.items() if t.translation_status != "human_reviewed"]
    if unreviewed:
        raise ValidationError(f"Translations not human_reviewed: {unreviewed}")
    if rev.rules_check == QuestionRevision.RulesCheck.CONFLICT:
        raise ValidationError(f"Conflicts with the traffic rules: {rev.rules_check_note}")
    problems = _content_problems(rev, trs, options)
    if problems:
        raise ValidationError(f"Content is incomplete: {'; '.join(problems)}")


def _content_problems(rev, trs: dict, options: list) -> list[str]:
    """What a draft import (importer `drafts=True`) let through as warnings."""
    problems = []
    today = timezone.localdate()
    problems += [
        i.message for i in validate_license(rev.question.source.license, on=today, what="source")
    ]
    for lang, t in trs.items():
        fields = [("stem", t.stem, T.MAX_STEM), ("explanation", t.explanation, T.MAX_EXPLANATION)]
        for o in options:
            texts = {ot.lang: ot.text for ot in o.translations.all()}
            fields.append((f"option {o.position}", texts.get(lang, ""), T.MAX_OPTION))
        for name, value, max_len in fields:
            problems += [f"{lang} {name}: {e}" for e in T.lint(value, lang=lang, max_len=max_len)]
    for m in rev.media.select_related("asset__license"):
        a = m.asset
        alts = (a.alt_text_uz_latn, a.alt_text_uz_cyrl, a.alt_text_ru)
        if not all(alt.strip() for alt in alts):
            problems.append(f"{a.storage_key}: alt text missing")
        problems += [i.message for i in validate_license(a.license, on=today, what=a.storage_key)]
    return problems


@transaction.atomic
def submit_for_review(rev: QuestionRevision) -> QuestionRevision:
    if rev.status != R.DRAFT:
        raise ValidationError("Only a draft can be submitted for review.")
    check_publishable(rev)
    stems, options = revision_payload(rev)
    # The hash is fixed while still draft, then the revision becomes immutable.
    rev.content_hash = T.content_hash(stems, options)
    rev.save()
    rev.status = R.IN_REVIEW
    rev.save(update_fields=["status"])
    Question.objects.filter(pk=rev.question_id).update(status=Question.Status.IN_REVIEW)
    return rev


@transaction.atomic
def approve(rev: QuestionRevision, reviewer) -> QuestionRevision:
    if rev.status != R.IN_REVIEW:
        raise ValidationError("Only a revision in review can be approved.")
    if reviewer is None or reviewer.pk == rev.author_id:
        raise PermissionDenied("The reviewer must be a different person from the author.")
    rev.status = R.APPROVED
    rev.reviewer = reviewer
    rev.reviewed_at = timezone.now()
    rev.save(update_fields=["status", "reviewer", "reviewed_at"])
    Question.objects.filter(pk=rev.question_id).update(status=Question.Status.APPROVED)
    return rev


@transaction.atomic
def publish(rev: QuestionRevision) -> QuestionRevision:
    if rev.status != R.APPROVED:
        raise ValidationError("Only an approved revision can be published.")
    q = Question.objects.select_for_update().get(pk=rev.question_id)
    previous = q.current_published_revision
    if previous is not None and previous.pk != rev.pk:
        previous.status = R.SUPERSEDED
        previous.save(update_fields=["status"])
    rev.status = R.PUBLISHED
    rev.save(update_fields=["status"])
    q.current_published_revision = rev
    q.status = Question.Status.PUBLISHED
    q.save(update_fields=["current_published_revision", "status"])
    return rev


@transaction.atomic
def archive(question: Question) -> Question:
    question.status = Question.Status.ARCHIVED
    question.save(update_fields=["status"])
    return question


@transaction.atomic
def new_revision(base: QuestionRevision, *, author, change_note: str) -> QuestionRevision:
    """Copy `base` into a new draft revision for corrections."""
    last = base.question.revisions.order_by("-revision_no").first()
    draft = QuestionRevision.objects.create(
        question=base.question,
        revision_no=last.revision_no + 1,
        difficulty=base.difficulty,
        question_type=base.question_type,
        effective_from=base.effective_from,
        effective_until=base.effective_until,
        change_note=change_note,
        author=author,
    )
    draft.rule_clauses.set(base.rule_clauses.all())
    for t in base.translations.all():
        QuestionTranslation.objects.create(
            revision=draft,
            lang=t.lang,
            stem=t.stem,
            explanation=t.explanation,
            translation_status=t.translation_status,
        )
    for o in base.options.all():
        new_o = AnswerOption.objects.create(
            revision=draft, position=o.position, is_correct=o.is_correct
        )
        for ot in o.translations.all():
            AnswerOptionTranslation.objects.create(
                option=new_o, lang=ot.lang, text=ot.text, why_incorrect=ot.why_incorrect
            )
    for m in base.media.all():
        RevisionMedia.objects.create(revision=draft, asset=m.asset, role=m.role)
    Question.objects.filter(pk=base.question_id).exclude(status=Question.Status.PUBLISHED).update(
        status=Question.Status.DRAFT
    )
    return draft
