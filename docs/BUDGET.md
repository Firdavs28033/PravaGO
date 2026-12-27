# PravaGO — Budget and Expense Ledger

Status: **Phase 0, v0.1** (2026-12-11).

## 1. Rules (PO, 2026-12-11)
- Initial **cash budget target: $200**. This is a planning target, not a guarantee of total production cost.
- **No purchase, paid API activation, subscription or other expense without the PO's explicit written approval.** Each expense is proposed here first (status `proposed`), then marked `approved` / `rejected` by the PO, and finally `paid` with the date and amount.
- Prefer existing accounts, open-source and free tools, offline-first design, minimal infrastructure, GitHub Actions within available limits.
- Avoid: microservices, Kubernetes, expensive SaaS, premature scaling, paid infrastructure before it is needed, full 3D engines in the MVP, unnecessary third-party integrations.
- Prices below are **public list prices or placeholders to verify at the time of purchase**; nothing here is a quote.

## 2. Expense ledger

| Date | Item | Amount | Phase | Status | Approved by |
|---|---|---|---|---|---|
| — | No expenses incurred so far | $0 | 0 | — | — |
| 2026-12-11 | Phase 1: GitHub Actions (free minutes), open-source dependencies, Google Fonts (Inter, OFL), local Docker images | $0 | 1 | — | — |
| 2026-12-15 | Phase 2: open-source dependencies only (cryptography, flutter_svg, crypto, uuid); no hosting, no paid APIs | $0 | 2 | — | — |
| 2026-12-15 | Phase 3: no new dependencies, no services, no paid APIs | $0 | 3 | — | — |
| 2026-12-15 | Phase 4: no new dependencies, no services, no paid APIs | $0 | 4 | — | — |
| 2026-12-16 | Phase 5: open-source dependencies only (PyJWT, drf-spectacular); k6 (open source) for a local load test. **No SMS provider, no VPS, no Firebase project created** | $0 | 5 | — | — |
| 2026-12-17 | Phase 5: SMS replaced by the free "Log In With Telegram" (PO decision); new open-source dependency flutter_web_auth_2. No paid service | $0 | 5 | — | — |
| 2026-12-27 | Phase 6: open-source dependencies only (pgvector, anthropic SDK); embeddings run in-process. **No AI provider account, key or paid call** | $0 | 6 | — | — |

**Total spent: $0 of $200.**

## 3. Free resources used (no cash cost)
Flutter, Dart, Django, DRF, PostgreSQL, Redis, Celery, Docker/Compose, GitHub repository and Actions (within the account's available minutes), open-source scanners (gitleaks, osv-scanner, pip-audit, Trivy, Bandit), lex.uz (public legislation), Inter font (OFL), Material Symbols (Apache 2.0), Flame (MIT). The Claude Code sessions used to build the project are outside this cash budget.

## 4. Proposed allocation of the $200 target (all items need approval before spending)

| # | Item | When needed | Planned cap | Notes |
|---|---|---|---|---|
| B1 | Google Play developer account | First Play upload (Phase 5, internal testing) | $25 one-time (public list price; verify) — **$0 if the PO's existing account is used** | O-13 |
| B2 | Small VPS in Uzbekistan for closed beta (Docker Compose) | Phase 5 | to be quoted; target ≤ $60 for the beta period | D-06, O-06c |
| B3 | Domain name + DNS | Phase 5 | to be quoted; target ≤ $15/year | — |
| B4 | LLM API usage with a hard monthly limit | Phase 6 | target ≤ $50 total for beta, enforced by the budget kill-switch | D-08, O-01 |
| B5 | ~~SMS OTP~~ — dropped 2026-12-17: sign-in uses the free Telegram login | — | $0 | O-01 |
| B6 | Reserve | — | remainder (≈ $20) | — |

Not in the $200 target (decide later): Apple Developer Program ($99/year public list price; only when iOS work starts), legal counsel, content authors/instructors, commissioned illustrations, low-end test device (PO-owned device preferred), external penetration test (before commercial launch), Sentry paid tier (free tier first).

### Waiting for a PO decision (Phase 5)
- **B2 + B3 (VPS + domain)** are needed for the staging deployment, the k6 run on staging and the OWASP ZAP baseline (ROADMAP Phase 5). Not purchased.
- **Telegram login (replaces B5, free)**: the PO creates the bot in @BotFather and registers the redirect URIs (steps in `docs/TELEGRAM_LOGIN.md`). Until then staging/production answer `503 telegram_unavailable`.
- **Firebase (FCM push)**: free tier, but the project must be created by the PO under their Google account; its config files must never be committed.

### Waiting for a PO decision (Phase 6): AI provider (B4)
Public list prices as of 2026-12-10, verify before activation; per-answer costs are estimates, no paid call was made.

| Option | Estimated cost per new explanation | Proposed monthly cap |
|---|---|---|
| Stay without a provider (current) | $0 | — |
| Claude Haiku 5.5 | ≈ $0.001 | $10 |
| Claude Sonnet 5.6 | ≈ $0.02 | $25 (≈ 1,200 new explanations) |

A shared explanation is paid for once and then served from the cache. The PO creates the API key; it goes only into the secret manager.

## 5. Cost controls built into the architecture
- Offline-first app: Phases 1–4 need no server.
- Reviewed explanations bundled offline; AI only for cache misses, with per-user quotas and a global monthly budget kill-switch.
- Guest mode first; accounts through the free Telegram login (no SMS cost).
- Single VPS with Docker Compose; no managed Kubernetes or paid SaaS before measured need.
- GitHub Actions: Linux runners only until iOS work; cache dependencies; run heavy jobs (APK build) only on PRs to `main` and tags.

## 6. Review cadence
Updated in every phase PR (CLAUDE.md rule 5 applies): new proposed items, approvals, actual spend.
