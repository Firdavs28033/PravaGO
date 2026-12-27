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

### Comparison with the Traffic Rules text
Every question (key, explanation, clause; pictures looked at) was compared once with the text of resolution 172 in its 30 October 2026 version and appendices 1–3. This is a desk check done with AI help. **It is not an instructor's check.**

| Result | Questions | Meaning |
|---|---|---|
| `confirmed` | 1,205 | The key follows from the cited clause |
| `conflict` | 54 | 27: the key, picture or question does not fit the current text; 27: the key is right, the explanation is wrong |
| `unconfirmed` | 126 | 100 are outside the Rules (first aid, driving technique, vehicle dynamics, one sum); 26 cannot be settled from the text |

The 180 items are listed for the PO in the project's private files. First-aid items also need a medical professional. Open legal point: clause 132 and the later clauses 115¹–115² differ on when other vehicles may enter a public-transport lane.

Nothing is published until it passes the review workflow.

## Beta set (2026-12-28)
The PO decided to start the beta with the 1,205 `confirmed` questions; the other 180 wait for corrections. A private preview pack was built from them (`CONTENT_PACKS.md`, "Private preview"). It is not in this repository.

| | |
|---|---|
| Questions / pictures | 1,205 / 801; pack 41 MB |
| Tickets | 120 of 10 questions, regrouped in the source order (98 of the 139 source tickets had lost a question or were short); 5 questions are in no ticket |
| Topics | 12 of 14 have questions; first aid and driving technique are empty because their questions are among the 180. Weights are the topic's share of the set, not an official distribution |
| Licence category | B only. No category A1 tickets |
| Russian | the 230 missing texts were filled with machine drafts |

Before testers outside the team may use it (`CONTENT_POLICY.md` §4): a person reviews the texts in all three languages, a qualified instructor approves each question, 801 pictures get alt text in three languages, 2 questions with too long options are shortened, the beta signing keys are created offline.
