"""Import of official rule texts (format ``pravago-rules-import/1``).

A new version always starts as ``draft``. A person compares it with the
official publication and activates it (``activate``); only active versions
reach the knowledge base. No text is ever generated or guessed here.
"""

from __future__ import annotations

import datetime as dt
import re

from django.core.exceptions import ValidationError
from django.db import transaction

from apps.audit import services as audit
from apps.content.models import (
    LANGS,
    QuestionRevision,
    RuleClause,
    RuleDocument,
    RuleDocumentVersion,
)
from apps.content.services import text as T

FORMAT = "pravago-rules-import/1"
MAX_CLAUSE = 20_000
_REF = re.compile(r"^\d{1,4}[¹²³⁴⁵⁶⁷⁸⁹⁰]*(\.\d{1,3})*$")
# "13. Matn" / "13.2. Matn" / "20¹. Matn" at the start of a line.
_CLAUSE_START = re.compile(r"^\s*(\d{1,4}[¹²³⁴⁵⁶⁷⁸⁹⁰]*(?:\.\d{1,3})*)\.\s+(?=\S)")
_HEADING = re.compile(
    r"^\s*(?:\d+-?\s*(?:bob|боб)|[IVXLC]+\.?\s*(?:bob|боб)|глава\s+\d+|§\s*\d+)\b", re.IGNORECASE
)


class RulesImportError(ValueError):
    def __init__(self, errors: list[str]):
        self.errors = errors
        super().__init__("\n".join(errors[:50]))


def parse_rules_text(text: str, lang: str) -> list[dict]:
    """Split a numbered official text into clauses. Lines before the first
    number and chapter headings are skipped; unnumbered lines continue the
    current clause."""
    clauses: list[dict] = []
    for line in text.replace("\t", " ").splitlines():
        if not line.strip() or _HEADING.match(line):
            continue
        m = _CLAUSE_START.match(line)
        if m:
            clauses.append({"ref": m[1], "lang": lang, "text": line[m.end() :].strip()})
        elif clauses:
            clauses[-1]["text"] += "\n" + line.strip()
    return clauses


def _validate(data: dict) -> list[str]:
    errors = []
    if data.get("format") != FORMAT:
        return [f"unsupported format {data.get('format')!r}"]
    ver = data.get("version") or {}
    if not (data.get("document") or {}).get("code"):
        errors.append("document.code is required")
    if not ver.get("label"):
        errors.append("version.label is required")
    try:
        dt.date.fromisoformat(ver.get("effective_from") or "")
    except ValueError:
        errors.append("version.effective_from must be an ISO date")
    if not data.get("clauses"):
        errors.append("no clauses")
    seen = set()
    for c in data.get("clauses") or []:
        ref, lang, text = c.get("ref", ""), c.get("lang"), c.get("text", "")
        where = f"clause {ref!r} ({lang})"
        if not _REF.match(ref):
            errors.append(f"{where}: bad reference")
        if lang not in LANGS:
            errors.append(f"{where}: bad language")
            continue
        if (ref, lang) in seen:
            errors.append(f"{where}: duplicated")
        seen.add((ref, lang))
        # Official texts use typographic quotes, so the apostrophe lint of
        # editorial content does not apply.
        issues = [e for e in T.lint(text, lang=lang, max_len=MAX_CLAUSE) if e != "uz_apostrophe"]
        errors += [f"{where}: {e}" for e in issues]
    return errors


@transaction.atomic
def import_rules(data: dict) -> RuleDocumentVersion:
    if errors := _validate(data):
        raise RulesImportError(errors)
    d, v = data["document"], data["version"]
    doc, _ = RuleDocument.objects.get_or_create(
        code=d["code"], defaults={"title": d.get("title") or d["code"]}
    )
    ver, _ = RuleDocumentVersion.objects.get_or_create(
        document=doc,
        version_label=v["label"],
        defaults={
            "effective_from": dt.date.fromisoformat(v["effective_from"]),
            "source_url": v.get("source_url", ""),
            "official_publication_ref": v.get("official_publication_ref", ""),
        },
    )
    if ver.status != RuleDocumentVersion.Status.DRAFT:
        raise RulesImportError([f"{ver} is {ver.status}: import changes under a new version label"])
    # Several files (one per language) may be imported into the same draft.
    for c in data["clauses"]:
        RuleClause.objects.update_or_create(
            document_version=ver,
            clause_ref=c["ref"],
            lang=c["lang"],
            defaults={"text": c["text"].strip()},
        )
    return ver


def affected_questions(old: RuleDocumentVersion | None, new: RuleDocumentVersion) -> list[str]:
    """Published questions linked to a clause whose text changed or vanished."""
    if old is None:
        return []
    fresh = {(c.clause_ref, c.lang): c.text for c in new.clauses.all()}
    changed = [c.pk for c in old.clauses.all() if fresh.get((c.clause_ref, c.lang)) != c.text]
    return sorted(
        QuestionRevision.objects.filter(
            status=QuestionRevision.Status.PUBLISHED, rule_clauses__in=changed
        )
        .values_list("question__public_code", flat=True)
        .distinct()
    )


@transaction.atomic
def activate(ver: RuleDocumentVersion, *, actor) -> list[str]:
    """Make a checked draft the version in force. Returns the codes of
    questions an editor must re-check because their clause changed."""
    S = RuleDocumentVersion.Status
    if ver.status not in (S.DRAFT, S.VERIFIED):
        raise ValidationError(f"{ver} is {ver.status}; only a draft can be activated.")
    if not ver.source_url or not ver.official_publication_ref:
        raise ValidationError("Source URL and official publication reference are required.")
    if not ver.clauses.exists():
        raise ValidationError("The version has no clauses.")
    old = (
        RuleDocumentVersion.objects.select_for_update()
        .filter(document=ver.document, status=S.ACTIVE)
        .first()
    )
    affected = affected_questions(old, ver)
    if old is not None:
        old.status = S.SUPERSEDED
        old.effective_until = ver.effective_from
        old.save(update_fields=["status", "effective_until"])
    ver.status = S.ACTIVE
    ver.save(update_fields=["status"])
    audit.record(
        "knowledge.rules_activated",
        actor=actor,
        target_type="rule_document_version",
        target_id=ver.pk,
        affected_questions=len(affected),
    )
    return affected
