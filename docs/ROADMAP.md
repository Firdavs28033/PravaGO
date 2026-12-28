# PravaGO — Roadmap and Acceptance Criteria

Status: **Phase 0, v0.3** (2026-12-11) — competitive upgrade: P0/P1/P2 from `FEATURE_MATRIX.md` mapped to phases. Phases run sequentially; each phase starts only after written Product Owner approval of the previous one. Durations are rough estimates for one full-time engineer + part-time designer/content team and will be re-estimated at each phase start.

Every phase delivers: working source code, tests, documentation, security review, acceptance criteria results, known limitations and a git diff summary — in a PR that is **not merged without PO approval**.

## Release stages (same as PRD §4 and MONETIZATION §0)

| Stage | Phases required | Gate | Monetization |
|---|---|---|---|
| **M1 Internal alpha** | 1–4 | — | none |
| **M2 Closed beta = MVP** | 1–5 + 5b (AI moved out, PO decision 2026-12-27) | **G1** (minimum security & privacy, `SECURITY.md §15`) | free, no ads |
| **M3 Commercial release** | 1–8 + 10 | **G2** | Free + Premium, no ads |
| M4 B2B (deferred, D-10) | 9 | G2 + B2B review | school plans |

Phase 9 is deferred by D-10 and is **not** required for the commercial release; it may be scheduled after Phase 10. Interactive intersections (Phase 7) and Premium (Phase 8) **are** required for the commercial release (D-DS-6, D-07).

### Where the competitive modules land
| Phase | P0 additions | P1 additions (must not delay closed beta) |
|---|---|---|
| 2 | Marathon, saved, signs, search (FTS5, 3 scripts), reviewed option explanations, manual rule-update check | — |
| 3 | Basic stats free, readiness estimate | Exam replay |
| 4 | SRS + daily queue, mastery, adaptive, repeated mistakes, 14-day plan, 5-minute practice | Journey map (no locks), 30-day plan, difficulty progression, mistake classification, similar-question contrast, trap detector, flashcards, readiness breakdown |
| 5 | Accounts, sync | Knowledge Center extras (markings, gestures text, speeds, distances, cheat sheets), difficult questions (global) |
| 5b | Closes the P0 gaps found in phases 2–5: marathon, saved, search, short topic tests, every wrong option explained, content updates | — |
| 6 (after the MVP) | AI Mentor (cited, every option, follow-ups) | Personalised explanations, similar practice questions, automated rule-update monitoring |
| 7 | — | Traffic Lab incl. controller-gesture drills; XP, achievements, leaderboards; async Arena; daily challenges |
| 8 | — | Premium non-renewing passes (Model B, O-09), referral |
| between beta and 10 | — | Telegram Mini App **P1-lite** (O-10) — only if it does not delay the Android MVP |
| 10 | — | Gate G2 |
| Post-launch (P2) | — | Arena rooms and tournaments, Telegram full sync, voice, video lessons, fines, first aid, Drive 2.5D (Flame) then 3D (O-11), B2B (Phase 9) |

**Scope guard:** if a phase overruns, its P1 items move to a "P1 hardening" slot before Phase 10; the closed beta is never delayed by P1/P2 work.

## Android-first, low-cost strategy (O-12, lean budget)
- **Build and test Android first**; iOS is kept compatible (pure Flutter/Dart, no Android-only plugins without an iOS equivalent, CI runs `flutter analyze`/tests that are platform-neutral) but iOS builds, Apple account and App Store work wait until the Android MVP works (O-08).
- **No server until Phase 5:** Phases 1–4 deliver a fully offline Android app with a bundled starter pack; the backend exists only locally/CI.
- **Free tooling:** Flutter, Django, PostgreSQL, Redis, Docker Compose, GitHub Actions (within free/available minutes; Linux runners only — no macOS runners until iOS work starts), open-source scanners (gitleaks, osv-scanner, pip-audit, Trivy).
- **One small VPS** (Docker Compose) from Phase 5; no Kubernetes, no microservices, no paid SaaS before it is needed.
- **AI:** not in the MVP (PO decision 2026-12-27); reviewed explanations are bundled offline. Live LLM calls only in Phase 6 with a hard monthly cap approved by the PO.
- **Art:** original AI-assisted illustrations only where the tool's terms grant commercial usage rights; record the tool and terms in the asset licence record.
- **Every expense** is proposed in `BUDGET.md` and approved by the PO before it is incurred.

## Phase 0 — Product requirements and architecture (est. 1 week)
Deliverables: all docs in `docs/`, `CLAUDE.md`, `README.md`, saved design reference, verified legal references.
Acceptance criteria:
- [x] PO approved the architecture and recorded decisions D-01…D-12, D-M3 (2026-12-11).
- [x] Architecture corrections 1–10 and design decisions D-DS-1…7 applied (this PR).
- [x] Final product decisions O-09…O-12 and lean strategy recorded; final corrections applied (2026-12-11).
- [ ] PO approves merging PR #1.

## Phase 1 — Project foundation and design system (est. 2 weeks)
Scope — mobile: Flutter project, application ID + build flavours (`dev`, `staging`, `prod`), Riverpod, GoRouter, Drift/SQLite, l10n uz-Latn/uz-Cyrl/ru, design tokens, light/dark themes, reusable components, four-tab shell (Bosh sahifa · Oʻqish · Statistika · Profil), clearly labelled development screens, original placeholder illustrations. Backend: Django + DRF, PostgreSQL + Redis, dev/staging/production settings, Docker Compose, liveness/readiness endpoints, structured logging, env-var based secret management. CI: Flutter analyze + tests, Python lint + backend tests, secret scanning, dependency scanning, Android debug APK artifact, actions pinned by commit SHA, minimal workflow permissions.
Acceptance criteria (from the PO, 2026-12-11):
- [ ] `flutter analyze` reports zero issues.
- [ ] Actual Flutter tests pass (command output / CI link provided).
- [ ] Actual backend tests pass.
- [ ] Android debug APK builds successfully (CI artifact).
- [ ] All four navigation tabs work.
- [ ] All three interface languages work (runtime switch).
- [ ] Light and dark themes work.
- [ ] Golden screenshots provided (components + shell, light/dark); gradients and radii confirmed against the reference (D-DS-7).
- [ ] Approved UI design preserved.
- [ ] No production secrets committed (gitleaks clean).
- [ ] All unimplemented functionality clearly identified in the UI ("Tez kunda" / "DEV" labels) and in the PR.
- [ ] Dev-only cleartext exception exists only in the `dev` flavour (correction 8).
Environment limits (e.g., no Flutter/Android SDK locally) are documented; GitHub Actions is used where feasible.

## Phase 2 — Question database and offline test engine (est. 3 weeks)
Scope: content models + migrations; Django Admin CMS with workflow; CSV/JSON importer + validator; synthetic fixtures (≥ 200 questions across ≥ 8 topics, 3 scripts, with images); signed content-pack builder; mobile Drift content DB + pack verification; topic tests, tickets, mistakes review, signs encyclopedia (synthetic signs/art placeholders labelled), onboarding + category selection screens.
Acceptance criteria:
- [ ] Importer rejects every invalid case listed in CONTENT_POLICY §5 (unit test per rule).
- [ ] Production-channel pack build with synthetic content fails (test).
- [ ] Tampered pack (1 byte changed), lower `pack_version` (rollback), expired pack, revoked key and wrong channel are each handled as specified in ARCHITECTURE §4.3.1 (tests).
- [ ] Attempts reference immutable revisions; editing a published question creates a new revision (test).
- [ ] All test modes work in airplane mode (integration test).
- [ ] Question transition ≤ 100 ms p95 on reference device (profile trace attached).

## Phase 3 — Examination simulator and progress analytics (est. 2 weeks)
Scope: exam simulator driven by per-category versioned `ExamConfig` (B and A1 seeded from `LEGAL_REFERENCES.md`; free answer order; optional confirm; unanswered = incorrect), results screen, history, Results screen (Umumiy/Mavzular/Dinamika), home readiness card (estimate label).
Acceptance criteria:
- [x] Simulator honours every ExamConfig parameter (parameterized tests for B: pass at 18/20, fail at 17/20; A1: pass at 16/20, fail at 15/20; time-out at 1500 s); timer correct across app backgrounding.
- [x] A category without an approved config cannot start a simulation (test).
- [x] Statistics match a hand-computed fixture dataset exactly.
- [x] Readiness always shows the "learning estimate" label in all languages (widget test).

## Phase 4 — Adaptive learning and personalized study plans (est. 3 weeks)
Scope: see `SMART_LEARNING_ENGINE.md` — P0: SRS (SM-2 variant) + daily review queue, topic mastery, adaptive selection, repeated-mistake detection, readiness estimate, 14-day plan with reason codes, placement test; Dart + Python with shared golden vectors. P1 (may slip to P1 hardening): Journey, 30-day plan, difficulty progression, mistake classification, similar-question contrast, trap detector, flashcards.
Acceptance criteria:
- [x] Dart and Python engines produce identical outputs for 100 % of golden vectors (250/250).
- [x] Each plan task shows a human-readable reason (uz, uz-Cyrl, ru widget tests).
- [x] Simulation over synthetic learner profiles shows weak topics prioritised (`backend/apps/learning/tests/test_simulation.py`).
P1 items (Journey, 30-day plan, difficulty progression, mistake classification, similar-question contrast, trap detector, flashcards) moved to the "P1 hardening" slot (scope guard).

## Phase 5 — Backend, authentication and synchronization (est. 3 weeks)
Scope: Telegram login (replaces SMS OTP, PO decision 2026-12-17), JWT + refresh rotation, guest merge, sync events/state, account deletion/export, FCM reminders, OpenAPI published, rate limits, audit log; staging deployment.
Acceptance criteria:
- [x] Authz matrix test covers every endpoint × role; 0 failures.
- [x] Token reuse detection test passes; login limits enforced (Telegram login: single-use state, binding verifier, per-IP limits).
- [x] Offline answers made on two devices sync without loss or duplication; replaying a batch is a no-op; same `client_event_id` with a different payload returns 409 (integration tests).
- [ ] **Release gate G1 items owned by Phases 1–5 are met** (SECURITY §15) — partly; the rest needs staging and vendors (PROGRESS Phase 5).
- [ ] P95 ≤ 300 ms at 200 RPS on staging for sync/read endpoints (k6 report) — blocked on staging; local indicative run in `docs/reports/PHASE5_LOAD_TEST.md`.
- [ ] OWASP ZAP baseline: no High findings — blocked on staging.

## Phase 5b — MVP completion without AI (PO decision 2026-12-27)
Scope: the P0 features still missing after Phase 5: marathon, saved questions with sync, offline search in three scripts, topic tests of 10/20/all questions, explanation of every wrong option and a source sheet, signed content updates from the server, drafts of the privacy policy and beta terms.
Acceptance criteria:
- [x] Marathon gives every question of the category exactly once, survives leaving the test and can be restarted (tests).
- [x] Saved questions work offline and converge between two devices, removals included (tests).
- [x] The same words in Uzbek Latin, Uzbek Cyrillic and Russian find the same questions offline (tests).
- [x] A newer signed pack replaces the old one at the next start; tampered, foreign, revoked, older, oversized and interrupted downloads change nothing (tests).
- [ ] Privacy policy and beta terms reviewed by a lawyer and published (drafts in `legal/`).
- [ ] **Gate G1 passed → closed beta (free) may start** (needs real content, staging server and the items above).

## Phase 6 — AI instructor and verified knowledge base (est. 3 weeks) — deferred until after the MVP
**Deferred by the PO on 2026-12-27.** The implementation is kept in the unmerged PR #7. It is no longer required for the closed beta.
Scope: knowledge ingestion of the official rules text (once supplied), chunking + embeddings (pgvector), LLM gateway (provider-agnostic), structured explanations, caching, quotas, flagging, review queue, AI chat UI.
Acceptance criteria:
- [ ] Evaluation set of ≥ 100 question/answer pairs reviewed by an instructor: ≥ 95 % judged correct and correctly cited; 0 fabricated rule references.
- [ ] Out-of-scope / no-evidence prompts return `insufficient_evidence` ≥ 95 % of the time.
- [ ] Cache hit rate ≥ 80 % on replayed beta traffic; per-user quota enforced server-side.
- [ ] No provider key in the app binary (automated APK string scan).
- [ ] Unreviewed AI output is stored separately and labelled; cache keys follow ARCHITECTURE §7.
- [ ] The AI items of Gate G1 (`SECURITY.md §15`) are met before AI is switched on for testers.

## Phase 7 — Interactive traffic scenarios and gamification (est. 3 weeks)
Scope: Traffic Lab (`INTERACTIVE_SIMULATOR.md`) incl. controller-gesture drills; XP ledger, levels, achievements, daily challenges, regional leaderboards, async Arena challenges (all server-validated). Rated duels were built ahead of this phase at the PO's request (2026-12-28, `DUELS.md`).
Acceptance criteria: scenarios run ≥ 55 fps on reference device; XP cannot be granted from client-only input (security test); leaderboard correct on fixtures.

## Phase 8 — Premium billing and monetization (est. 2–3 weeks)
Scope: plans/entitlements, Play Billing + StoreKit 2, server verification + webhooks, paywall per design, trials, promo codes, referral.
Acceptance criteria: sandbox pass purchases, repeat purchases (expiry extension), expiry and refunds/voided purchases reflected server-side within 1 min; forged receipt rejected; entitlement never granted by client alone; no auto-renewing products.

## Phase 9 — Driving school administration (est. 3 weeks) — deferred (D-10), not required for commercial release
Scope: Flutter Web dashboard, organisations, groups, invites, instructor views, reports (CSV/PDF), B2B billing.
Acceptance criteria: instructors cannot access other schools' data (IDOR tests); reports match fixture data.

## Phase 10 — Security, performance and release preparation (est. 3 weeks)
Scope: Play Integrity / App Attest, external pen test, performance tuning on low-end devices, accessibility audit, store listings, privacy policy/ToS, production deployment, backups + restore drill, monitoring/alerts.
Acceptance criteria: **Gate G2** passed (SECURITY §15); crash-free ≥ 99.5 % in closed beta; WCAG AA audit passed; restore drill completed within RTO; no open High/Critical findings. Phase 10 runs after Phases 7 and 8 and before the commercial release.

## Indicative total
≈ 31–33 weeks of engineering effort, excluding content creation/licensing, legal work, and store review time. Original/partner content authoring (D-02) is on the **critical path** for M2 (closed beta). The official rules text is available (`LEGAL_REFERENCES.md`).
