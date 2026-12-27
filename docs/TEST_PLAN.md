# PravaGO — Test Plan

Status: **Phase 0, v0.2** (2026-12-11). No application code exists yet, so **no application tests have been run.** This plan defines how quality will be verified from Phase 1 onward.

## 1. Test pyramid

| Level | Mobile (Flutter) | Backend (Django) | Target |
|---|---|---|---|
| Unit | `flutter test` — domain use cases, learning engine, mappers, notifiers | `pytest` — domain services, serializers, permissions | ≥ 85 % line coverage on `domain/` layers; ≥ 75 % overall |
| Widget / component | Widget tests + **golden tests** for every design-system component (light/dark, text scale 1.0/1.3/2.0, 3 locales) | — | All DS components |
| Integration | `integration_test` on emulator: onboarding, test flow, offline mode, pack update | API tests with PostgreSQL + Redis in Docker (pytest-django, factory_boy) | All critical flows |
| Contract | Generated Dart client from OpenAPI; schema-drift check | `drf-spectacular` schema diff in CI | 0 unreviewed changes |
| End-to-end | Mobile → staging API smoke suite (Phase 5+) | — | Before each release |
| Performance | `flutter drive --profile` traces on reference low-end device; app size check | k6 load tests on staging | Budgets in PRD §6 |
| Security | MobSF static scan of APK, APK secret scan | Authz matrix, IDOR, rate-limit, JWT tests, Bandit, ZAP baseline | No High/Critical |
| Accessibility | Semantics tests, contrast checks on tokens, manual TalkBack/VoiceOver pass | — | WCAG 2.2 AA |
| Localization | Missing-key and unused-key check across ARB files; pseudo-locale long-string test | Localized error messages | 100 % keys |
| AI quality | — | Offline eval set (≥ 100 items) scored by instructors; grounding check; regression on prompt/KB changes | See ROADMAP Phase 6 |

## 2. Shared golden vectors
The adaptive learning engine is implemented in Dart (offline) and Python (server). `content/test-vectors/learning/*.json` holds inputs and expected outputs; both test suites load the same files.

## 2a. Mandatory test cases added by the architecture review
- Exam configs: B pass at 18/20 and fail at 17/20; A1 pass at 16/20 and fail at 15/20; unanswered = incorrect; time-out at 1500 s; automatic fail at the 3rd (B) / 5th (A1) mistake; no config → simulator unavailable.
- Sync idempotency: replayed batch = no-op; same `client_event_id` + different payload/user → 409; partial failure rolls back the batch.
- Historical consistency: attempts render with their original revision after the question is revised/archived.
- Content packs: tamper, rollback (lower version), expired, revoked key, wrong channel, synthetic in beta/prod, `minimum_app_version`.
- AI caches: user-specific cache never served to another user; `kb_version`/`prompt_version` change invalidates; unreviewed AI output always labelled.
- Release builds: no cleartext exception outside `dev`; `check --deploy` clean.

## 2b. Competitive-module tests
- Smart Learning Engine golden vectors (≥ 200), no-lock UI test for Journey, readiness label test.
- Similar-pair diff correctness (unit) and contrast-note presence before publish.
- Search: transliteration set ≥ 200 queries, p95 ≤ 100 ms on reference device.
- Traffic Lab: scenario JSON schema validation, renderer golden tests, fps budget traces, reviewer-required check.
- Arena: server-side scoring only, response-time floor, replay/forged submission tests.
- Telegram (P2): `initData` HMAC valid/tampered/expired tests.
- Monetization: transparency checklist automated where possible (no countdown widgets without a server end date; badge = computed discount).
- Each measurable target in `COMPETITIVE_ADVANTAGES.md` has an analytics event defined before closed beta.

## 3. Test data
- Synthetic fixtures only (`content/fixtures/synthetic/`), never production data.
- Factories for users/attempts; deterministic seeds.

## 4. Environments
- Local: docker compose.
- CI: GitHub Actions (ubuntu-latest for backend + Flutter unit/widget/golden; Android emulator job for integration tests; macOS runner for iOS build in Phase 5+).
- Staging: mirrors production configuration with synthetic or licensed-staging content.

## 5. Requirement traceability
Every FR/NFR ID in `PRD.md` maps to at least one automated test or a documented manual check. A traceability table (`docs/TRACEABILITY.md`) will be generated from test tags (`@Tags(['FR-T-3'])`, `@pytest.mark.req("FR-T-3")`) starting in Phase 2.

## 6. Entry / exit criteria per phase
- Entry: phase scope approved by PO.
- Exit: all acceptance criteria in `ROADMAP.md` met **with real execution evidence** (CI run link or command output); failing or skipped tests are reported, never hidden; known limitations listed.

## 7. Reporting rules
- Report actual commands run and their results.
- Never mark a feature complete if it relies on mocks, placeholders or unfinished integrations; such items are listed explicitly as limitations.

## 8. Phase 0 verification actually performed
- Markdown link check of all documents in this PR (local script, results in the PR description).
- Legal sources read on lex.uz on 2026-12-11 (see `LEGAL_REFERENCES.md`).
- WCAG contrast ratios of design tokens computed with the WCAG 2.x formula (results in `DESIGN_SYSTEM.md §2.3`).
