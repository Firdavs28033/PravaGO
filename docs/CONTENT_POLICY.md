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

### 3.1 Partner source: Complexprogrammer.uz (option B)

| | |
|---|---|
| Material | About 1,385 questions with answers and explanations, and their 864 images, from `complexprogrammer.uz/avtotest` |
| Permission | Written reply on Telegram from the account "Complexprogrammer.uz", 2026-12-28 00:14 (Tashkent), to a request that listed the texts, the images, editing and translation into Uzbek Cyrillic and Russian, and use in a paid app: "bemalol foydalanishingiz mumkin … Xalqimiz uchun pulli bo'lsa ham zo'r dastur …" |
| Authorship | Asked at 00:16 whether they made the questions and images or took them from elsewhere; reply at 00:17: "O'zim tayyorlaganman. Bemalol foydalanishingiz mumkin." |
| Conditions | None on payment or attribution. We offered to name the site as the source, and the app does so ("Savol manbasi"). They asked to be shown any animated versions; that is the PO's decision. |
| Signed confirmation | Asked at 00:37; no document was signed. Reply at 00:39: "Men sizga ruxsat berayapmanku … xohlasangiz suhbatimizni o'zizga screenshot qilib oling …" (I am giving you permission; keep a screenshot of our chat if you like). |
| Evidence | Three screenshots in the project's private files (not in this public repository) |
| Licence code in the CMS | `COMPLEXPROGRAMMER-2026-12-28`, commercial use and modification allowed |

Known limits of this permission:
- It is written consent in Telegram, repeated three times, not a signed licence. The author was asked for a signature and pointed to the chat instead; the PO keeps the chat. Whether this is enough for the store release is a question for counsel (O-06).
- The site's own preview banner advertises its tests as "YHXBB rasmiy imtihon biletlari" (official exam tickets), while the author says they prepared them. We rely on the author's statement; we never present these questions as official (rule 2), and §8 applies if anyone else claims rights.
- Only items whose source address is on that site are covered; the importer refuses others.

**This repository is public.** The questions, explanations and images are never committed, in any form, including test data. They live in the project's private files and, once a server exists, in the CMS database and object storage. See `QUESTION_BANK_IMPORT.md`.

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
- Duplicate detection by `content_hash` (same words and same picture) and fuzzy similarity (pg_trgm) to flag near-copies.

**Draft imports** (`import_content --drafts`) may bring in items with unreviewed translations, empty or too long texts, or missing alt text. Such items stay drafts: submitting for review re-runs these checks and refuses until each one is fixed.

**Check against the rules text.** Each revision records `rules_check` (`not_checked`, `confirmed`, `unconfirmed`, `conflict`) and a note. It is a desk comparison with the Traffic Rules text, done with AI help on the PO's decision of 2026-12-28. It is not the reviewer's approval (§4) and must not be reported as an instructor's check. A `conflict` blocks publication.

## 6. AI-generated content
- AI explanations are stored separately from reviewed educational explanations and labelled in the UI as "AI izohi — tekshirilmagan".
- Pre-generated AI explanations stay `unreviewed` until an editor promotes them into a new editorial revision; unreviewed text may be shown only with the AI label and after passing automated grounding checks.
- AI must not create new questions for production without full editorial review.
- AI must state uncertainty instead of guessing; it must never fabricate laws, articles, fines or sign numbers.

## 7. Artwork
- Traffic signs: drawn in-house as vectors following official specifications. A sign whose official picture we cannot confirm is left out, and only signs ticked as reviewed leave the dev channel (`docs/ROAD_SIGNS.md`).
- 3D cars and scenes: original commissions or licensed stock with commercial rights; no manufacturer logos or identifiable trade dress.
- Licence records kept for every asset.

## 8. Takedown
If a rights holder claims infringement, the item is archived within 24 h pending review, and a new pack is published.
