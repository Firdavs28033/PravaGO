# Partner question bank — import

How the licensed Complexprogrammer.uz bank (permission: `CONTENT_POLICY.md` §3.1) gets into the CMS.
**The bank is never committed: this repository is public.**

## Private files
In the project's private files, folder `content-import/`:

| File | What it is |
|---|---|
| `questions.json`, `images/` | Converted import file (`pravago-content-import/1`) and WebP images, at most 960 px wide (29 MB instead of 192 MB) |
| `profile.json` | Licence, source, 14 topics, and the Traffic Rules clauses (VM 172/2022, edition of 2026-10-30) for rule references |
| `enrichment.json` | Per question: topic, rule references, result of the rules check |

The original bank on the PO's computer is only read, never changed.

## Steps
```bash
cd backend
python manage.py convert_question_bank <bank>/questions.json --originals <bank>/.cache \
  --enrichment enrichment.json --profile profile.json --media-root <shrunk copy> --out-dir <private dir>
python manage.py import_content <private dir>/questions.json --drafts
```
`--media-root` holds the images as WebP at most 960 px wide; the converter checks this and refuses anything else. Shrink a copy first with any image tool (the first run used quality 72); the shrunk set in `content-import/images/` can be used as it is. The converter does not decode images, so the backend needs no image library.

`--originals` are the partner's own rows; they carry the Russian text. Importing twice adds a second draft revision to each question; import into an empty database, then correct items in the CMS.

## What the converter does
- Uzbek Latin: taken from the PO's edited copy; apostrophes corrected to ʻ and ʼ. Wording is not changed.
- Russian: the partner's text, only for fields whose Uzbek was not edited later. Otherwise it is left empty, so an outdated translation cannot look finished.
- Uzbek Cyrillic: rule-based transliteration, a machine draft.
- Topics: proposed by keywords; an editor confirms them.
- All translations are `machine_draft`; difficulty is 3 for all.

## Result of the run on 2026-12-28 (local database)
1,385 questions, 139 tickets and 864 images imported; none rejected. Still to finish, as reported by the tools:

| | |
|---|---|
| Translations to review | 4,155 (1,385 × 3 languages) |
| Questions whose Russian is incomplete | 107 |
| Texts longer than the 300-character option limit | 5 |
| Images without alt text | 864 |

No content pack was built from the bank: nothing is published until it passes the review workflow.
