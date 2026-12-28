"""JSON content importer (format `pravago-content-import/1`).

All-or-nothing: the whole file is validated first and nothing is written if
any error is found. Imported questions start as `draft` revisions. Only
synthetic development fixtures may be auto-published (`publish_synthetic`),
and that still goes through the normal workflow with a separate reviewer.
"""

import datetime as dt
import json
import uuid
from dataclasses import dataclass, field, replace
from pathlib import Path

from django.contrib.auth import get_user_model
from django.db import transaction

from ..models import (
    LANGS,
    AnswerOption,
    AnswerOptionTranslation,
    Category,
    License,
    MediaAsset,
    Question,
    QuestionRevision,
    QuestionTranslation,
    RevisionMedia,
    RuleClause,
    RuleDocument,
    RuleDocumentVersion,
    Sign,
    Source,
    Ticket,
    TicketItem,
    Topic,
)
from . import text as T
from . import workflow
from .validation import Issue, media_checksums, validate_media, validate_question

FORMAT = "pravago-content-import/1"

# Unfinished editorial work. With `drafts=True` these are reported as warnings,
# because the item only enters the CMS as a draft; `workflow.check_publishable`
# refuses to send it any further until each of them is fixed.
DRAFT_ALLOWED = {
    "translation_not_reviewed",
    "media_alt_text_missing",
    "text_empty",
    "text_too_long",
}


class ImportFailed(Exception):
    def __init__(self, issues: list[Issue]):
        self.issues = issues
        super().__init__("\n".join(f"[{i.code}] {i.message}" for i in issues[:50]))


@dataclass
class ImportResult:
    questions: int = 0
    tickets: int = 0
    media: int = 0
    signs: int = 0
    warnings: list[Issue] = field(default_factory=list)


def _date(value):
    return dt.date.fromisoformat(value) if value else None


def _random_ids(*_parts) -> dict:
    return {}  # real content: the model's random UUIDs


_FIXTURE_NS = uuid.uuid5(uuid.NAMESPACE_URL, "https://pravago.uz/fixtures/synthetic")


def _stable_ids(*parts) -> dict:
    """Same ids on every import of the synthetic fixtures, so a freshly
    imported dev server knows the revisions of the bundled dev pack."""
    return {"id": uuid.uuid5(_FIXTURE_NS, ":".join(str(p) for p in parts))}


def _upsert(model, ids, *, defaults: dict, **lookup):
    key = (model.__name__.lower(), *(getattr(v, "pk", v) for v in lookup.values()))
    return model.objects.update_or_create(
        **lookup, defaults=defaults, create_defaults={**defaults, **ids(*key)}
    )


def _upsert_reference_data(data: dict, ids=_random_ids) -> Source | None:
    for lic in data.get("licenses", []):
        _upsert(
            License,
            ids,
            code=lic["code"],
            defaults={
                "allows_commercial_use": lic.get("allows_commercial_use", False),
                "allows_modification": lic.get("allows_modification", False),
                "valid_from": _date(lic.get("valid_from")),
                "valid_until": _date(lic.get("valid_until")),
            },
        )
    for c in data.get("categories", []):
        _upsert(
            Category,
            ids,
            slug=c["slug"],
            defaults={
                "name_uz_latn": c["name"]["uz_latn"],
                "name_uz_cyrl": c["name"]["uz_cyrl"],
                "name_ru": c["name"]["ru"],
                "sort_order": c.get("sort_order", 0),
            },
        )
    for t in data.get("topics", []):
        _upsert(
            Topic,
            ids,
            slug=t["slug"],
            defaults={
                "category": Category.objects.get(slug=t["category"]),
                "name_uz_latn": t["name"]["uz_latn"],
                "name_uz_cyrl": t["name"]["uz_cyrl"],
                "name_ru": t["name"]["ru"],
                "exam_weight": t.get("exam_weight", 0),
                "sort_order": t.get("sort_order", 0),
            },
        )
    for d in data.get("rule_documents", []):
        doc, _ = _upsert(
            RuleDocument, ids, code=d["code"], defaults={"title": d.get("title", d["code"])}
        )
        for v in d.get("versions", []):
            ver, _ = _upsert(
                RuleDocumentVersion,
                ids,
                document=doc,
                version_label=v["label"],
                defaults={
                    "effective_from": _date(v["effective_from"]),
                    "status": v.get("status", "draft"),
                    "source_url": v.get("source_url", ""),
                },
            )
            for cl in v.get("clauses", []):
                _upsert(
                    RuleClause,
                    ids,
                    document_version=ver,
                    clause_ref=cl["ref"],
                    lang=cl["lang"],
                    defaults={"text": cl["text"]},
                )
    src = data.get("source")
    if not src or not License.objects.filter(code=src.get("license")).exists():
        return None
    source, _ = _upsert(
        Source,
        ids,
        name=src["name"],
        kind=src["kind"],
        defaults={
            "license": License.objects.get(code=src["license"]),
            "contact": src.get("contact", ""),
            "agreement_ref": src.get("agreement_ref", ""),
        },
    )
    return source


def _hash(q: dict) -> str | None:
    tr = q.get("translations") or {}
    if not all(lang in tr for lang in LANGS) or not q.get("options"):
        return None
    return T.content_hash({lang: tr[lang].get("stem", "") for lang in LANGS}, q["options"])


def _create_revision(q: dict, question: Question, revision_no: int, author, media_by_key, ids):
    rev = QuestionRevision.objects.create(
        **ids("revision", q["code"], revision_no, _hash(q)),
        content_hash=_hash(q) or "",
        question=question,
        revision_no=revision_no,
        difficulty=q.get("difficulty", 3),
        effective_from=_date(q.get("effective_from")),
        change_note=q.get("change_note", "imported"),
        rules_check=(q.get("rules_check") or {}).get("result", "not_checked"),
        rules_check_note=(q.get("rules_check") or {}).get("note", ""),
        author=author,
    )
    for ref in q.get("rule_refs") or []:
        rev.rule_clauses.add(
            *RuleClause.objects.filter(
                document_version__document__code=ref["document"],
                document_version__version_label=ref["version"],
                clause_ref=ref["clause"],
            )
        )
    for lang in LANGS:
        t = q["translations"][lang]
        QuestionTranslation.objects.create(
            revision=rev,
            lang=lang,
            stem=t["stem"],
            explanation=t["explanation"],
            translation_status=t["status"],
        )
    for pos, o in enumerate(q["options"], start=1):
        opt = AnswerOption.objects.create(
            **ids("option", rev.id, pos), revision=rev, position=pos, is_correct=o["correct"]
        )
        for lang in LANGS:
            AnswerOptionTranslation.objects.create(
                option=opt,
                lang=lang,
                text=o["text"][lang],
                why_incorrect=(o.get("why_incorrect") or {}).get(lang, ""),
            )
    for key in q.get("media") or []:
        RevisionMedia.objects.create(revision=rev, asset=media_by_key[key])
    return rev


def import_file(
    path: Path,
    *,
    author,
    media_root: Path | None = None,
    publish_synthetic: bool = False,
    reviewer=None,
    today: dt.date | None = None,
    drafts: bool = False,
) -> ImportResult:
    data = json.loads(Path(path).read_text(encoding="utf-8"))
    return import_data(
        data,
        author=author,
        media_root=media_root if media_root is not None else Path(path).parent,
        publish_synthetic=publish_synthetic,
        reviewer=reviewer,
        today=today,
        drafts=drafts,
    )


def import_data(
    data: dict,
    *,
    author,
    media_root: Path | None,
    publish_synthetic: bool = False,
    reviewer=None,
    today: dt.date | None = None,
    drafts: bool = False,
) -> ImportResult:
    try:
        return _import_data(
            data,
            author=author,
            media_root=media_root,
            publish_synthetic=publish_synthetic,
            reviewer=reviewer,
            today=today,
            drafts=drafts,
        )
    except (KeyError, TypeError, AttributeError, ValueError) as exc:
        raise ImportFailed([Issue("malformed", f"Malformed import file: {exc!r}")]) from exc


@transaction.atomic
def _import_data(
    data: dict,
    *,
    author,
    media_root: Path | None,
    publish_synthetic: bool = False,
    reviewer=None,
    today: dt.date | None = None,
    drafts: bool = False,
) -> ImportResult:
    today = today or dt.date.today()
    if data.get("format") != FORMAT:
        raise ImportFailed([Issue("format", f"Unsupported format: {data.get('format')!r}")])

    ids = _stable_ids if publish_synthetic else _random_ids
    source = _upsert_reference_data(data, ids)
    media_index = {m["key"]: m for m in data.get("media", [])}

    issues: list[Issue] = []
    for key, m in media_index.items():
        issues += validate_media(m, media_root=media_root, on=today, what=f"media {key}")
    seen_codes = set()
    seen_hashes: dict[tuple, str] = {}
    for q in data.get("questions", []):
        code = q.get("code")
        if code in seen_codes:
            issues.append(Issue("duplicate_code", f"{code}: duplicated in file"))
        seen_codes.add(code)
        if not Topic.objects.filter(slug=q.get("topic")).exists():
            issues.append(Issue("topic_missing", f"{code}: unknown topic {q.get('topic')!r}"))
        issues += validate_question(
            q,
            source=source,
            media_index=media_index,
            media_root=media_root,
            on=today,
            exclude_question_code=code,
        )
        result_code = (q.get("rules_check") or {}).get("result", "not_checked")
        if result_code not in QuestionRevision.RulesCheck.values:
            issues.append(Issue("rules_check_invalid", f"{code}: rules_check {result_code!r}"))
        h = _hash(q)
        # The same words about another picture are another question.
        key = (h, media_checksums(q, media_index))
        if h is not None and key in seen_hashes:
            issues.append(Issue("duplicate_content", f"{code}: identical to {seen_hashes[key]}"))
        elif h is not None:
            seen_hashes[key] = code
    for sg in data.get("signs", []):
        issues += _validate_sign(sg, source=source, media_index=media_index)
    for t in data.get("tickets", []):
        for qcode in t.get("questions", []):
            if qcode not in seen_codes and not Question.objects.filter(public_code=qcode).exists():
                issues.append(
                    Issue("ticket_question_missing", f"ticket {t.get('code')}: unknown {qcode}")
                )
    if drafts:
        issues = [replace(i, severity="warning") if i.code in DRAFT_ALLOWED else i for i in issues]
    errors = [i for i in issues if i.severity == "error"]
    if errors:
        transaction.set_rollback(True)
        raise ImportFailed(errors)

    if publish_synthetic and drafts:
        raise ImportFailed([Issue("publish_not_allowed", "Unfinished drafts cannot be published")])
    if publish_synthetic and (source is None or source.kind != Source.Kind.SYNTHETIC):
        transaction.set_rollback(True)
        raise ImportFailed(
            [Issue("publish_not_allowed", "Only synthetic fixtures may be auto-published")]
        )

    # Read before the media rows change: a new drawing keeps its storage key.
    sign_state = {
        s.code: _sign_state(s)
        for s in Sign.objects.filter(
            code__in=[sg["code"] for sg in data.get("signs", [])]
        ).select_related("media")
    }
    result = ImportResult(warnings=[i for i in issues if i.severity == "warning"])
    media_by_key = {}
    for key, m in media_index.items():
        asset, _ = _upsert(
            MediaAsset,
            ids,
            storage_key=m["file"],
            defaults={
                "kind": m.get("kind", "svg"),
                "sha256": m["sha256"],
                "width": m.get("width"),
                "height": m.get("height"),
                "bytes": m.get("bytes") or (media_root / m["file"]).stat().st_size,
                "license": License.objects.get(code=m["license"]),
                "alt_text_uz_latn": m["alt"]["uz_latn"],
                "alt_text_uz_cyrl": m["alt"]["uz_cyrl"],
                "alt_text_ru": m["alt"]["ru"],
            },
        )
        media_by_key[key] = asset
        result.media += 1

    for q in data.get("questions", []):
        question, _created = Question.objects.get_or_create(
            public_code=q["code"],
            defaults={
                "topic": Topic.objects.get(slug=q["topic"]),
                "source": source,
                **ids("question", q["code"]),
            },
        )
        last = question.revisions.order_by("-revision_no").first()
        rev = _create_revision(
            q, question, (last.revision_no + 1) if last else 1, author, media_by_key, ids
        )
        if publish_synthetic:
            workflow.submit_for_review(rev)
            workflow.approve(rev, reviewer)
            workflow.publish(rev)
        result.questions += 1

    for order, sg in enumerate(data.get("signs", [])):
        before = sign_state.get(sg["code"])
        sign, _ = _upsert(
            Sign,
            ids,
            code=sg["code"],
            defaults={
                "group": sg["group"],
                "name_uz_latn": sg["name"]["uz_latn"],
                "name_uz_cyrl": sg["name"]["uz_cyrl"],
                "name_ru": sg["name"]["ru"],
                "description_uz_latn": sg["description"]["uz_latn"],
                "description_uz_cyrl": sg["description"]["uz_cyrl"],
                "description_ru": sg["description"]["ru"],
                "media": media_by_key[sg["media"]],
                "source": source,
                "sort_order": order,
            },
        )
        if sign.reviewed and before != _sign_state(sign):
            sign.reviewed = False  # the instructor approved something else
            sign.save(update_fields=["reviewed"])
        result.signs += 1

    for t in data.get("tickets", []):
        ticket, _ = _upsert(
            Ticket,
            ids,
            code=t["code"],
            defaults={
                "name_uz_latn": t["name"]["uz_latn"],
                "name_uz_cyrl": t["name"]["uz_cyrl"],
                "name_ru": t["name"]["ru"],
                "kind": t.get("kind", Ticket.Kind.CUSTOM_SET),
                "category_code": t.get("category", "B"),
                "status": Question.Status.PUBLISHED if publish_synthetic else Question.Status.DRAFT,
            },
        )
        ticket.items.all().delete()
        for pos, code in enumerate(t["questions"], start=1):
            TicketItem.objects.create(
                ticket=ticket, question=Question.objects.get(public_code=code), position=pos
            )
        result.tickets += 1
    return result


def _sign_state(s: Sign) -> tuple:
    """What an instructor approves: the meaning, the texts and the picture."""
    return (
        s.group, s.name_uz_latn, s.name_uz_cyrl, s.name_ru, s.description_uz_latn,
        s.description_uz_cyrl, s.description_ru, s.media.sha256,
    )  # fmt: skip


def _validate_sign(sg: dict, *, source: Source | None, media_index: dict) -> list[Issue]:
    code = sg.get("code", "?")
    issues = []
    if sg.get("media") not in media_index:
        issues.append(Issue("media_missing", f"sign {code}: media not declared"))
    synthetic = source is not None and source.kind == Source.Kind.SYNTHETIC
    for lang in LANGS:
        name = (sg.get("name") or {}).get(lang, "")
        desc = (sg.get("description") or {}).get(lang, "")
        for e in T.lint(name, lang=lang, max_len=200) + T.lint(desc, lang=lang, max_len=1000):
            issues.append(Issue(e, f"sign {code}: {lang}: {e}"))
        if synthetic and not name.startswith(T.SYNTHETIC_MARKER):
            issues.append(Issue("synthetic_marker_missing", f"sign {code}: {lang} name unmarked"))
    return issues


def system_users():
    """Importer and reviewer accounts used for synthetic fixtures only."""
    User = get_user_model()
    author, _ = User.objects.get_or_create(username="synthetic-importer")
    reviewer, _ = User.objects.get_or_create(username="synthetic-reviewer")
    return author, reviewer


def draft_author():
    """Account that owns imported real drafts, so a person can review them."""
    return get_user_model().objects.get_or_create(username="content-importer")[0]
