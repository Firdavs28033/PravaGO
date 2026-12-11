# PravaGO — Deployment

Status: **Draft — Phase 0.** Nothing is deployed yet. Hosting provider depends on PRD decision D-06 (personal-data localization).

## 1. Environments
| Env | Purpose | Data | Deploy trigger |
|---|---|---|---|
| local | Development | Synthetic | `docker compose up` |
| staging | QA, beta, store review | Synthetic / licensed-staging | Merge to `main` (after PO approval) → automatic |
| production | Users | Real | Tagged release `vX.Y.Z` + manual approval in GitHub Environments |

## 2. Backend runtime (target)
- Container images built in CI (multi-stage, non-root user, distroless/slim base), scanned with Trivy, pushed to GHCR with immutable digests.
- Services: `api` (Gunicorn + Uvicorn workers), `worker` (Celery), `beat`, `nginx` (TLS termination, static), PostgreSQL 16 + pgvector (managed or HA pair), Redis 7, S3-compatible object storage, CDN for content packs/media.
- Initial production sizing (estimate for ≤ 50k MAU): 2 × app VMs (2 vCPU / 4 GB), 1 × worker VM, PostgreSQL 2 vCPU / 8 GB with replica, Redis 1 GB. Re-evaluate after beta load tests.
- Migrations run as a separate one-off job before rolling out new app containers; backwards-compatible (expand → migrate → contract).

## 3. Mobile release
- Android: App Bundle signed with Play App Signing; upload key kept outside Git (CI secret). Tracks: internal → closed → open → production with staged rollout (10 % → 50 % → 100 %).
- iOS: Xcode Cloud or GitHub macOS runners + Fastlane; TestFlight → App Store with phased release.
- Build flavours: `dev`, `staging`, `prod` with separate API base URLs, Firebase projects and content-pack channels. Production flavour refuses synthetic packs.
- Minimum OS: Android 8.1 (API 27), iOS 15 — pending D-09.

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
Backend: redeploy previous image digest (migrations are backwards-compatible). Mobile: halt staged rollout; server-side feature flags and `min_supported_version` for critical issues. Content: re-publish previous pack version.
