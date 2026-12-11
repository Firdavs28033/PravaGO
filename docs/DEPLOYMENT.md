# PravaGO — Deployment

Status: **Phase 0, v0.2** (2026-12-11). Nothing is deployed yet. D-06: production personal data will be hosted in Uzbekistan, subject to legal verification. Releases follow the stages in PRD §4 with Gates G1/G2 (`SECURITY.md §15`).

## 1. Environments
| Env | Purpose | Data | Deploy trigger |
|---|---|---|---|
| local | Development | Synthetic | `docker compose up` |
| staging | QA, beta, store review | Synthetic / licensed-staging | Merge to `main` (after PO approval) → automatic |
| beta | Closed-beta testers (free) | Original/licensed content only | Tagged `vX.Y.Z-beta.N` after Gate G1 + PO approval |
| production | Users | Real | Tagged release `vX.Y.Z` after Gate G2 + manual PO approval in GitHub Environments |

## 2. Backend runtime (target)
- Container images built in CI (multi-stage, non-root user, distroless/slim base), scanned with Trivy, pushed to GHCR with immutable digests.
- Services: `api` (Gunicorn + Uvicorn workers), `worker` (Celery), `beat`, `nginx` (TLS termination, static), PostgreSQL 16 + pgvector (managed or HA pair), Redis 7, S3-compatible object storage, CDN for content packs/media.
- **Lean start (PO, 2026-12-11):** closed beta runs on **one small VPS** with Docker Compose (api, worker, PostgreSQL, Redis) and daily encrypted off-site backups; no Kubernetes, no managed cluster. Split into separate DB/app hosts only when monitoring shows the need. Costs approved via `BUDGET.md`.
- Migrations run as a separate one-off job before rolling out new app containers; backwards-compatible (expand → migrate → contract).

## 3. Mobile release
- Android: App Bundle signed with Play App Signing; upload key kept outside Git (CI secret). Tracks: internal → closed → open → production with staged rollout (10 % → 50 % → 100 %).
- iOS: Xcode Cloud or GitHub macOS runners + Fastlane; TestFlight → App Store with phased release.
- Build flavours: `dev`, `staging`, `prod` (beta builds are `prod` flavour on the `beta` content channel) with separate API base URLs, Firebase projects and content-pack channels. Beta/production refuse synthetic packs. Only `dev` allows cleartext to localhost/emulator (`SECURITY.md §16`).
- Minimum OS: Android 8.1 (API 27), iOS 15 — approved (D-09), subject to dependency compatibility.

## 4. CI/CD (GitHub Actions)
1. `ci.yml` on every PR: lint, type-check, unit/widget/golden tests, backend tests with services, OpenAPI drift, i18n check, gitleaks, osv-scanner, pip-audit, Bandit.
2. `build.yml`: Android APK/AAB (debug for PRs, release for tags), iOS build (Phase 5+), backend image.
3. `deploy-staging.yml`: on `main` after merge.
4. `deploy-prod.yml`: on tag, requires manual approval by PO.
Branch protection: `main` requires PR, green CI, PO approval; force-push disabled.

## 5. Configuration and secrets
Twelve-factor env vars; `.env.example` documents keys without values. Secrets from GitHub Environments / cloud secret manager. See `SECURITY.md §7`.

## 6. Observability
Sentry (mobile + backend) with release tracking and PII scrubbing; JSON logs shipped to central logging; Prometheus metrics + alerting on error rate, latency, queue depth, AI spend, SMS spend; uptime monitor on `/health/ready`.

## 7. Backup and disaster recovery
- Daily encrypted full backups + WAL archiving (PITR), 30-day retention, off-site copy.
- Object storage versioning for media and packs.
- Quarterly restore drill: restore to a scratch environment, run smoke tests, record duration vs RTO 4 h. Log of drills kept below.

| Date | Type | Result | Duration |
|---|---|---|---|
| — | none yet | — | — |

## 8. Rollback
Backend: redeploy previous image digest (migrations are backwards-compatible). Mobile: halt staged rollout; server-side feature flags and `min_supported_version` for critical issues. Content: never serve an older pack; publish the previous content as a **new, higher** `pack_version` and revoke the bad one (`ARCHITECTURE.md §4.3.2`).

## 9. Content-pack signing operations
- Root key ceremony (two custodians), pack-signing key issuance, 6-month rotation and emergency revocation follow `ARCHITECTURE.md §4.3.2`; each ceremony is logged in the audit log with no key material.
