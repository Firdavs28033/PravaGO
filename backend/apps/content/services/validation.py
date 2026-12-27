"""Content validation (docs/CONTENT_POLICY.md §5).

`validate_question` works on the import payload (a dict) and returns a list
of `Issue`s. Errors block import/publish; warnings (near-duplicates) are
flagged for an editor.
"""

import datetime as dt
import hashlib
from dataclasses import dataclass
from pathlib import Path

from django.contrib.postgres.search import TrigramSimilarity

from ..models import LANGS, License, QuestionRevision, QuestionTranslation, RuleClause, Source
from . import text as T

NEAR_DUPLICATE_THRESHOLD = 0.9


@dataclass(frozen=True)
class Issue:
    code: str
    message: str
    severity: str = "error"  # or "warning"


def _err(code, message):
    return Issue(code, message)


def media_checksums(q: dict, media_index: dict) -> frozenset:
    return frozenset((media_index.get(k) or {}).get("sha256") for k in q.get("media") or [])


def validate_license(lic: License | None, *, on: dt.date, what: str) -> list[Issue]:
    if lic is None:
        return [_err("license_missing", f"{what}: licence is missing")]
    issues = []
    if not lic.allows_commercial_use:
        issues.append(
            _err("license_not_commercial", f"{what}: licence {lic.code} forbids commercial use")
        )
    if not lic.is_valid_on(on):
        issues.append(_err("license_not_valid", f"{what}: licence {lic.code} is not valid on {on}"))
    return issues


def validate_question(
    q: dict,
    *,
    source: Source | None,
    media_index: dict,
    media_root: Path | None,
    on: dt.date,
    exclude_question_code: str | None = None,
) -> list[Issue]:
    issues: list[Issue] = []
    code = q.get("code", "?")

    # Source and licence.
    if source is None:
        issues.append(_err("source_missing", f"{code}: source is missing"))
    else:
        issues += validate_license(source.license, on=on, what=f"{code} source")

    # Options.
    options = q.get("options") or []
    if not 2 <= len(options) <= 5:
        issues.append(_err("options_count", f"{code}: needs 2-5 options, has {len(options)}"))
    n_correct = sum(1 for o in options if o.get("correct") is True)
    if n_correct != 1:
        issues.append(
            _err(
                "exactly_one_correct", f"{code}: needs exactly one correct option, has {n_correct}"
            )
        )

    # Languages and review status.
    translations = q.get("translations") or {}
    for lang in LANGS:
        t = translations.get(lang)
        if not t:
            issues.append(_err("language_missing", f"{code}: {lang} translation missing"))
            continue
        if t.get("status") != QuestionTranslation.Status.HUMAN_REVIEWED:
            issues.append(_err("translation_not_reviewed", f"{code}: {lang} is not human_reviewed"))
        for field, max_len in (("stem", T.MAX_STEM), ("explanation", T.MAX_EXPLANATION)):
            for e in T.lint(t.get(field, ""), lang=lang, max_len=max_len):
                issues.append(_err(e, f"{code}: {lang} {field}: {e}"))
        for i, o in enumerate(options):
            txt = (o.get("text") or {}).get(lang, "")
            for e in T.lint(txt, lang=lang, max_len=T.MAX_OPTION):
                issues.append(_err(e, f"{code}: {lang} option {i + 1}: {e}"))
        texts = [T.normalize((o.get("text") or {}).get(lang, "")) for o in options]
        texts = [t for t in texts if t]  # an empty text is already reported by the lint
        if len(set(texts)) != len(texts):
            issues.append(_err("duplicate_options", f"{code}: duplicate options in {lang}"))

    # Synthetic marker: synthetic content must be visibly marked, real content must not be.
    stems = [((translations.get(lang) or {}).get("stem") or "") for lang in LANGS]
    synthetic = source is not None and source.kind == Source.Kind.SYNTHETIC
    marked = all(s.startswith(T.SYNTHETIC_MARKER) for s in stems)
    if synthetic and not marked:
        issues.append(
            _err("synthetic_marker_missing", f"{code}: synthetic stems must start with [SYNTHETIC]")
        )
    if not synthetic and any(T.SYNTHETIC_MARKER in s for s in stems):
        issues.append(
            _err(
                "synthetic_marker_on_real_content",
                f"{code}: [SYNTHETIC] marker on non-synthetic content",
            )
        )

    # Rule references must resolve to an active clause.
    for ref in q.get("rule_refs") or []:
        clauses = RuleClause.objects.filter(
            document_version__document__code=ref.get("document"),
            document_version__version_label=ref.get("version"),
            clause_ref=ref.get("clause"),
        ).select_related("document_version")
        if not clauses:
            issues.append(
                _err("rule_reference_unresolved", f"{code}: rule reference {ref} not found")
            )
        elif not all(c.is_active for c in clauses):
            issues.append(
                _err("rule_reference_inactive", f"{code}: rule reference {ref} is not active")
            )

    # Media.
    for key in q.get("media") or []:
        m = media_index.get(key)
        if m is None:
            issues.append(_err("media_missing", f"{code}: media {key} not declared"))
            continue
        issues += validate_media(m, media_root=media_root, on=on, what=f"{code} media {key}")

    # Duplicates.
    if translations and options and all(lang in translations for lang in LANGS):
        h = T.content_hash({lang: translations[lang].get("stem", "") for lang in LANGS}, options)
        dup = QuestionRevision.objects.filter(content_hash=h)
        if exclude_question_code:
            dup = dup.exclude(question__public_code=exclude_question_code)
        pictures = media_checksums(q, media_index)
        if any(frozenset(r.media.values_list("asset__sha256", flat=True)) == pictures for r in dup):
            issues.append(_err("duplicate_content", f"{code}: identical content already exists"))
        stem = (translations.get("uz_latn") or {}).get("stem", "")
        if stem:
            near = (
                QuestionTranslation.objects.filter(lang="uz_latn")
                .annotate(sim=TrigramSimilarity("stem", stem))
                .filter(sim__gte=NEAR_DUPLICATE_THRESHOLD)
            )
            if exclude_question_code:
                near = near.exclude(revision__question__public_code=exclude_question_code)
            if near.exists() and not dup.exists():
                issues.append(
                    Issue("near_duplicate", f"{code}: very similar question exists", "warning")
                )
    return issues


def validate_media(m: dict, *, media_root: Path | None, on: dt.date, what: str) -> list[Issue]:
    issues = []
    for lang in LANGS:
        if not (m.get("alt") or {}).get(lang, "").strip():
            issues.append(_err("media_alt_text_missing", f"{what}: alt text missing for {lang}"))
    lic = License.objects.filter(code=m.get("license")).first()
    if lic is None:
        issues.append(_err("media_license_missing", f"{what}: licence missing"))
    else:
        issues += [
            Issue("media_" + i.code, i.message) for i in validate_license(lic, on=on, what=what)
        ]
    if media_root is not None:
        root = media_root.resolve()
        path = (root / m.get("file", "")).resolve()
        if not path.is_relative_to(root):
            issues.append(_err("media_path_invalid", f"{what}: file path escapes the media root"))
        elif not m.get("file") or not path.is_file():
            issues.append(_err("media_file_missing", f"{what}: file not found"))
        elif hashlib.sha256(path.read_bytes()).hexdigest() != m.get("sha256"):
            issues.append(_err("media_checksum_mismatch", f"{what}: SHA-256 mismatch"))
    return issues
