# PravaGO — Content Policy

Status: **Phase 0, v0.2** (2026-12-11). Applies to questions, explanations, traffic-rule texts, sign artwork, illustrations, video and AI-generated text.

## 1. Non-negotiable rules
1. **No copying** of questions, explanations, images or UI from competitor apps, websites, books or videos without a written licence.
2. **No invented "official" exam questions.** We never present our own questions as official examination questions.
3. Development uses **synthetic fixtures** only, clearly labelled. Beta and production builds refuse packs that contain them.
4. Every production item must pass **editorial validation** (author ≠ reviewer) before publication.
5. Every item records **source, licence, effective date and revision history**.
6. Rule references must point to an **official, citable** publication of the applicable traffic rules / legislation, with version and effective date.

## 2. Synthetic development fixtures
- Location: `content/fixtures/synthetic/`.
- Every record has `source.kind = "synthetic"`, licence `SYNTHETIC-DEV`, and the stem is prefixed with `[SYNTHETIC]`.
- The content-pack builder refuses to build a `production` pack containing synthetic items (DB CHECK + builder test). The production app refuses to load a pack whose `contains_synthetic = true`.
- Synthetic questions are written to test software behaviour (lengths, images, three scripts, edge cases), **not** to teach real rules; they may be deliberately generic.

## 3. Sources for production content

**PO decision D-02 (2026-12-11): original, independently authored questions + licensed partner content.** Synthetic fixtures only in development.

Legal basis for rule references: `LEGAL_REFERENCES.md` (Traffic Rules — VM 172/2022; exam regulations — VM 408/2018 Annex 21). The official theory questions are approved by the Ministry of Internal Affairs (Annex 21, item 20¹). **Official legislation is not authorization to copy a third-party or official examination question bank.** Our questions must be independently written from the rules text; similarity checks (§5) flag near-copies of any known external material supplied to the editors.

Options considered:
| Option | Notes |
|---|---|
| A. Official question bank | Only with written permission from the rights holder; confirm whether redistribution in a commercial app is allowed. |
| B. Partner driving school / publisher | Licence agreement covering commercial, offline, modification and translation rights; warranty of originality. |
| C. In-house authored | Written by qualified instructors from the official rules text; legal review that the rules text itself may be quoted. |

Chosen path: **C + B**. Option A only with written permission. Quoting legislation text in explanations is planned; legal counsel to confirm (O-06).

## 4. Editorial workflow
`draft → in_review → approved → published → archived`
- **Author** creates/edits drafts; **reviewer** (qualified instructor) checks correctness, rule reference, language quality in all three scripts, and image clarity.
- uz-Cyrl text may be produced by transliteration tooling but must be marked `human_reviewed` before publishing.
- Each publish creates an immutable revision; corrections create a new revision with a change note.
- When a rule document is superseded, all linked questions are automatically moved to `in_review`.

## 5. Validation checks (automated, at import and before publish)
- Exactly one correct option; **2–5 options** (matches the exam format, Annex 21 item 24); no duplicate options.
- All three languages present and `human_reviewed` (or the item is excluded from that language).
- Rule reference resolves to an `active` clause.
- Source and licence present; licence allows commercial use and is valid on the publish date.
- Media assets exist, checksum matches, have alt text in all languages, and have a licence.
- Text lint: length limits, forbidden characters, correct Uzbek apostrophes (ʻ ʼ), no HTML.
- Duplicate detection by `content_hash` and fuzzy similarity (pg_trgm) to flag near-copies.

## 6. AI-generated content
- AI explanations are stored separately from reviewed educational explanations and labelled in the UI as "AI izohi — tekshirilmagan".
- Pre-generated AI explanations stay `unreviewed` until an editor promotes them into a new editorial revision; unreviewed text may be shown only with the AI label and after passing automated grounding checks.
- Promotion: Django Admin turns an AI explanation into a **draft** revision; the normal two-person review then applies.
- AI must not create new questions for production without full editorial review.
- AI must state uncertainty instead of guessing; it must never fabricate laws, articles, fines or sign numbers.

## 7. Artwork
- Traffic signs: drawn in-house as vectors following official specifications.
- 3D cars and scenes: original commissions or licensed stock with commercial rights; no manufacturer logos or identifiable trade dress.
- Licence records kept for every asset.

## 8. Takedown
If a rights holder claims infringement, the item is archived within 24 h pending review, and a new pack is published.
