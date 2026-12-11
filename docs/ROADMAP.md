# PravaGO — Roadmap and Acceptance Criteria

Status: **Draft — Phase 0.** Phases run sequentially; each phase starts only after written Product Owner approval of the previous one. Durations are rough estimates for one full-time engineer + part-time designer/content team and will be re-estimated at each phase start.

Every phase delivers: working source code, tests, documentation, security review, acceptance criteria results, known limitations and a git diff summary — in a PR that is **not merged without PO approval**.

## Milestones

| Milestone | Phases | Outcome |
|---|---|---|
| **M0 Plan** | 0 | Approved requirements, architecture, design system |
| **M1 Offline learning app (internal alpha)** | 1–4 | Full offline learner experience on synthetic content |
| **M2 MVP (closed beta)** | 5–6 | Accounts, sync, AI instructor, licensed content |
| **M3 Engagement & revenue** | 7–8 | Scenarios, gamification, Premium |
| **M4 B2B & launch** | 9–10 | Driving schools, hardening, store release |

## Phase 0 — Product requirements and architecture (est. 1 week)
Deliverables: all docs in `docs/`, `CLAUDE.md`, `README.md`, saved design reference.
Acceptance criteria:
- [ ] PO approves PRD scope, MVP split and phase order (D-01).
- [ ] PO answers or defers every decision in PRD §8, DESIGN_SYSTEM §10, MONETIZATION §6.
- [ ] Environment gaps listed in `ENVIRONMENT.md` acknowledged.

## Phase 1 — Project foundation and design system (est. 2 weeks)
Scope: monorepo skeleton; Flutter app (Riverpod, GoRouter, Dio, Drift, Freezed, secure storage, l10n uz-Latn/uz-Cyrl/ru); theme from DESIGN_SYSTEM tokens (light/dark); component library (buttons, option tile, cards, chips, readiness ring/bar, bottom nav); app shell with 4 tabs and placeholder screens explicitly marked; Django project skeleton with health endpoint, settings split, structlog; docker-compose (Postgres+pgvector, Redis, MinIO); GitHub Actions CI; pre-commit (ruff, mypy, gitleaks, dart format/analyze).
Acceptance criteria:
- [ ] `flutter analyze` 0 issues; `flutter test` passes incl. golden tests of every DS component in light/dark at text scale 1.0 and 1.3.
- [ ] Golden screenshots of components visually match the approved reference (side-by-side review by PO).
- [ ] App builds release APK (split per ABI) ≤ 20 MB arm64 for the shell.
- [ ] Cold start of the shell ≤ 2 s on the reference low-end device (or emulator profile if no device — stated as such).
- [ ] Locale switch works at runtime for all 3 locales; CI fails on missing ARB keys.
- [ ] `docker compose up` starts backend; `pytest` passes; `/api/v1/health/live` returns 200.
- [ ] CI runs lint, tests, gitleaks, dependency scan on every PR.

## Phase 2 — Question database and offline test engine (est. 3 weeks)
Scope: content models + migrations; Django Admin CMS with workflow; CSV/JSON importer + validator; synthetic fixtures (≥ 200 questions across ≥ 8 topics, 3 scripts, with images); signed content-pack builder; mobile Drift content DB + pack verification; topic tests, tickets, mistakes review, signs encyclopedia (synthetic signs/art placeholders labelled), onboarding + category selection screens.
Acceptance criteria:
- [ ] Importer rejects every invalid case listed in CONTENT_POLICY §5 (unit test per rule).
- [ ] Production-channel pack build with synthetic content fails (test).
- [ ] Tampered pack (1 byte changed) is rejected by the app (test).
- [ ] All test modes work in airplane mode (integration test).
- [ ] Question transition ≤ 100 ms p95 on reference device (profile trace attached).

## Phase 3 — Examination simulator and progress analytics (est. 2 weeks)
Scope: configurable exam simulator (timer, mistake rules from `ExamConfig`), results screen, history, Results screen (Umumiy/Mavzular/Dinamika), home readiness card (estimate label).
Acceptance criteria:
- [ ] Simulator honours every ExamConfig parameter (parameterized tests); timer correct across app backgrounding.
- [ ] Statistics match a hand-computed fixture dataset exactly.
- [ ] Readiness always shows the "learning estimate" label in all languages (widget test).

## Phase 4 — Adaptive learning and personalized study plans (est. 3 weeks)
Scope: SRS (SM-2 variant), topic mastery, readiness estimate, 14-day plan generator with reason codes, placement test; Dart + Python implementations with shared golden vectors.
Acceptance criteria:
- [ ] Dart and Python engines produce identical outputs for 100 % of golden vectors.
- [ ] Each plan task shows a human-readable reason.
- [ ] Simulation over synthetic learner profiles shows weak topics prioritised (documented test).

## Phase 5 — Backend, authentication and synchronization (est. 3 weeks)
Scope: OTP auth, JWT + refresh rotation, guest merge, sync events/state, account deletion/export, FCM reminders, OpenAPI published, rate limits, audit log; staging deployment.
Acceptance criteria:
- [ ] Authz matrix test covers every endpoint × role; 0 failures.
- [ ] Token reuse detection test passes; OTP limits enforced.
- [ ] Offline answers made on two devices sync without loss or duplication (integration test).
- [ ] P95 ≤ 300 ms at 200 RPS on staging for sync/read endpoints (k6 report).
- [ ] OWASP ZAP baseline: no High findings.

## Phase 6 — AI instructor and verified knowledge base (est. 3 weeks)
Scope: knowledge ingestion of the official rules text (once supplied), chunking + embeddings (pgvector), LLM gateway (provider-agnostic), structured explanations, caching, quotas, flagging, review queue, AI chat UI.
Acceptance criteria:
- [ ] Evaluation set of ≥ 100 question/answer pairs reviewed by an instructor: ≥ 95 % judged correct and correctly cited; 0 fabricated rule references.
- [ ] Out-of-scope / no-evidence prompts return `insufficient_evidence` ≥ 95 % of the time.
- [ ] Cache hit rate ≥ 80 % on replayed beta traffic; per-user quota enforced server-side.
- [ ] No provider key in the app binary (automated APK string scan).

## Phase 7 — Interactive traffic scenarios and gamification (est. 3 weeks)
Scope: 2D/3D-style top-down intersection engine (data-driven scenarios), XP ledger, levels, achievements, daily challenges, regional leaderboards (server-computed).
Acceptance criteria: scenarios run ≥ 55 fps on reference device; XP cannot be granted from client-only input (security test); leaderboard correct on fixtures.

## Phase 8 — Premium billing and monetization (est. 2–3 weeks)
Scope: plans/entitlements, Play Billing + StoreKit 2, server verification + webhooks, paywall per design, trials, promo codes, referral.
Acceptance criteria: sandbox purchases/renewals/cancellations/refunds reflected server-side within 1 min; forged receipt rejected; entitlement never granted by client alone.

## Phase 9 — Driving school administration (est. 3 weeks)
Scope: Flutter Web dashboard, organisations, groups, invites, instructor views, reports (CSV/PDF), B2B billing.
Acceptance criteria: instructors cannot access other schools' data (IDOR tests); reports match fixture data.

## Phase 10 — Security, performance and release preparation (est. 3 weeks)
Scope: Play Integrity / App Attest, external pen test, performance tuning on low-end devices, accessibility audit, store listings, privacy policy/ToS, production deployment, backups + restore drill, monitoring/alerts.
Acceptance criteria: crash-free ≥ 99.5 % in closed beta; WCAG AA audit passed; restore drill completed within RTO; no open High/Critical findings.

## Indicative total
≈ 31–33 weeks of engineering effort, excluding content creation/licensing, legal work, and store review time. Content licensing (D-02) and the official rules text are on the **critical path** for M2.
