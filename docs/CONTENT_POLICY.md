# PravaGO — Content Policy

Status: **Draft — Phase 0.** Applies to questions, explanations, traffic-rule texts, sign artwork, illustrations, video and AI-generated text.

## 1. Non-negotiable rules
1. **No copying** of questions, explanations, images or UI from competitor apps, websites, books or videos without a written licence.
2. **No invented "official" exam questions.** We never present our own questions as official examination questions.
3. Development uses **synthetic fixtures** only, clearly labelled.
4. Every production item must pass **editorial validation** (author ≠ reviewer) before publication.
5. Every item records **source, licence, effective date and revision history**.
6. Rule references must point to an **official, citable** publication of the applicable traffic rules / legislation, with version and effective date.

## 2. Synthetic development fixtures
- Location: `content/fixtures/synthetic/`.
- Every record has `source.kind = "synthetic"`, licence `SYNTHETIC-DEV`, and the stem is prefixed with `[SYNTHETIC]`.
- The content-pack builder refuses to build a `production` pack containing synthetic items (DB CHECK + builder test). The production app refuses to load a pack whose `contains_synthetic = true`.
- Synthetic questions are written to test software behaviour (lengths, images, three scripts, edge cases), **not** to teach real rules; they may be deliberately generic.

## 3. Acceptable sources for production content (PO decision D-02)
| Option | Notes |
|---|---|
| A. Official question bank | Only with written permission from the rights holder; confirm whether redistribution in a commercial app is allowed. |
| B. Partner driving school / publisher | Licence agreement covering commercial, offline, modification and translation rights; warranty of originality. |
| C. In-house authored | Written by qualified instructors from the official rules text; legal review that the rules text itself may be quoted. |

Recommended path: **C + B**, with A pursued in parallel. Legislation texts are generally quotable, but this must be confirmed by legal counsel for Uzbekistan.

## 4. Editorial workflow
`draft → in_review → approved → published → archived`
- **Author** creates/edits drafts; **reviewer** (qualified instructor) checks correctness, rule reference, language quality in all three scripts, and image clarity.
- uz-Cyrl text may be produced by transliteration tooling but must be marked `human_reviewed` before publishing.
- Each publish creates an immutable revision; corrections create a new revision with a change note.
- When a rule document is superseded, all linked questions are automatically moved to `in_review`.

## 5. Validation checks (automated, at import and before publish)
- Exactly one correct option; 2–6 options; no duplicate options.
- All three languages present and `human_reviewed` (or the item is excluded from that language).
- Rule reference resolves to an `active` clause.
- Source and licence present; licence allows commercial use and is valid on the publish date.
- Media assets exist, checksum matches, have alt text in all languages, and have a licence.
- Text lint: length limits, forbidden characters, correct Uzbek apostrophes (ʻ ʼ), no HTML.
- Duplicate detection by `content_hash` and fuzzy similarity (pg_trgm) to flag near-copies.

## 6. AI-generated content
- AI explanations are labelled in the UI as AI-generated.
- Pre-generated explanations are stored as `unreviewed` and shown only after review **or** when they pass automated grounding checks (configurable, PO decision).
- AI must not create new questions for production without full editorial review.
- AI must state uncertainty instead of guessing; it must never fabricate laws, articles, fines or sign numbers.

## 7. Artwork
- Traffic signs: drawn in-house as vectors following official specifications.
- 3D cars and scenes: original commissions or licensed stock with commercial rights; no manufacturer logos or identifiable trade dress.
- Licence records kept for every asset.

## 8. Takedown
If a rights holder claims infringement, the item is archived within 24 h pending review, and a new pack is published.
