# AI instructor and knowledge base

Status: Phase 6 (2026-12-27). No AI provider is connected: `AI_PROVIDER=disabled` in staging/production, `fake` in dev/test. Connecting a paid provider is a PO decision (`BUDGET.md` B4).

## How an answer is made
1. **Reviewed text first.** If the question's editorial explanation covers what was asked, it is returned and no AI runs.
2. **Evidence.** Clauses linked to the question, else a hybrid search (full-text + vectors) in the active knowledge base. Below `AI_MIN_CONFIDENCE` the answer is `insufficient_evidence`: nothing is sent to a model.
3. **Cache.** Universal and option explanations are shared between learners; free-text answers are private to one learner (key includes the user id).
4. **Limits.** Daily quota per learner (Asia/Tashkent day, server-side), 10 requests per minute, and a monthly spend cap that reserves the worst-case cost *before* each call.
5. **Model call** through `apps/ai_tutor/providers/` (one adapter per vendor), with a timeout and a circuit breaker.
6. **Grounding check.** The answer is dropped unless the JSON matches the schema, every citation is one of the clauses that were supplied, and every clause number or quantity occurs in the cited text or the question. Learner text is never evidence.
7. **Label.** AI text is stored in `ai_*` tables and shown as "AI izohi — tekshirilmagan". It becomes reviewed only through a new editorial draft approved by a second person.

Without a provider, learners get reviewed explanations and, for free-text questions, the matching clauses of the rules.

## Loading the official rules
The text is not in the repository; the PO supplies it (`LEGAL_REFERENCES.md`, republication question O-06a).
```bash
python manage.py import_rules rules.json          # or numbered plain text with --lang and the document options (--help)
python manage.py build_knowledge_base --activate <version-id>   # after an editor checked the draft
```
The import needs a source URL and the official publication reference, creates a **draft**, and lists the questions affected by a new version. Activation supersedes the old version and builds a new `kb_version`, which invalidates every AI cache key. Synthetic rules are refused outside dev/test. JSON format: `pravago-rules-import/1`, see `apps/knowledge/services/rules_import.py`.

## Embeddings
`hashed-ngram-v1` runs in-process, is free and sends nothing outside. It is **lexical**: it matches word stems and spelling variants in both scripts, not meaning ("quvib oʻtish" does not find "obgon"). A semantic model can be added behind the `Embedder` protocol; a different vector size needs a migration.

## Evaluation
```bash
python manage.py run_ai_eval ../content/fixtures/synthetic/ai_eval.json           # retrieval and refusals, no model
python manage.py run_ai_eval cases.json --export sheet.csv  # answers for an instructor to judge
python manage.py run_ai_eval --score sheet.csv              # pass rate against the ROADMAP criteria
```
Synthetic result (2026-12-27, 132 cases, dev only): the right clause retrieved in 70 of 72 cases (97.2 %), 60 of 60 out-of-scope cases refused. The stop-word list was tuned on this same set, so expect lower numbers on real rules. It measures retrieval, not answer quality.

## Operations
| Task | Command | When |
|---|---|---|
| Delete chats > 30 days, cost rows > 13 months | `purge_ai_data` | daily (cron) |
| Prepare explanations for editors | `pregenerate_explanations --limit N` | by hand; spends from the monthly cap |
| Reports from learners | Django Admin → AI flags | daily during beta |

To connect Claude after approval: `AI_PROVIDER=anthropic`, `AI_MODEL`, `AI_MONTHLY_BUDGET_USD`, and `ANTHROPIC_API_KEY` from the secret manager. Production refuses to start without a key and a cap above zero. Set the same cap in the provider's console as a second barrier. To stop: `AI_PROVIDER=disabled` and restart.
