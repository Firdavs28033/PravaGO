# PravaGO — Security Requirements

Status: **Phase 0, v0.2** (2026-12-11). Baselines: OWASP **MASVS v2 (L1, with selected L2 controls)**, OWASP **API Security Top 10 (2023)**, OWASP ASVS 4.0 L2 for the web admin. Threats are analysed in `THREAT_MODEL.md`.

## 1. Golden rules
1. No secrets, credentials, private keys, API tokens or production data in Git — ever. Enforced by `gitleaks` pre-commit + CI.
2. Never disable a security control to make a test pass.
3. All authorization decisions are server-side. The mobile app is an untrusted client.
4. No AI provider keys, signing keys or store service-account keys in the mobile app.
5. Collect the minimum personal data; delete it when no longer needed.

## 2. Authentication and session management
- **Log In With Telegram** (PO decision 2026-12-17; no SMS): Telegram's OpenID Connect authorization code flow with PKCE (S256). The client secret and the PKCE verifier stay on the server; the ID token (RS256/ES256 only) is verified against Telegram's JWKS with issuer, audience (= bot client id), expiry and nonce checks. Each login `state` is single use and lives 10 minutes. The app binds the login to itself with a random `binding_verifier` whose SHA-256 is sent at start, so an app that intercepts the custom-scheme redirect cannot finish the login. Accounts are keyed by Telegram's `sub`; the phone number is taken only when Telegram marks it verified. Details: `docs/TELEGRAM_LOGIN.md`.
- Account deletion requires a fresh (≤ 10 min) Telegram re-authentication of the same Telegram account.
- **JWT access token**: 15 min, asymmetric signing (EdDSA/ES256), `aud`, `iss`, `jti`, `sub`, `device_id`. Key rotation via `kid` with JWKS-style key set.
- **Refresh token**: opaque random 256-bit, stored hashed, 30-day sliding expiry, **rotated on every use**, reuse detection revokes the whole token family.
- Tokens stored in Android Keystore / iOS Keychain via `flutter_secure_storage`; cleared on logout.
- Guest identities are device-bound and cannot access other users' data; guest → account merge requires a completed Telegram login.
- Admin/web: Django sessions, `Secure`, `HttpOnly`, `SameSite=Lax`, CSRF protection, mandatory TOTP 2FA for staff roles, session timeout 30 min idle.

## 3. Authorization (RBAC + object-level)
- Roles: `learner`, `content_editor`, `content_reviewer`, `instructor`, `school_admin`, `support`, `superadmin`.
- DRF permission classes per view + object-level checks in services (`user can only read own attempts`, `instructor only sees members of own groups`). Default-deny: every view must declare permissions; a CI test enumerates URL patterns and fails on any view without an explicit permission class.
- Entitlements (Premium, AI quota, org seats) are evaluated server-side on every request that depends on them. The client's view of entitlements is a cache only.
- Four-eyes rule for content publishing (author ≠ reviewer).

## 4. Input validation and output encoding
- DRF serializers with strict types, max lengths, enum validation; reject unknown fields on write endpoints.
- File imports: size limit, MIME sniffing, CSV injection neutralization on export (`=,+,-,@` prefixes), no macro formats.
- Media uploads (admin only): re-encode images server-side, strip metadata, scan size/dimension limits.
- ORM only; raw SQL forbidden except reviewed migrations.
- AI output rendered as plain text/limited Markdown; never as HTML/WebView.

## 5. Rate limiting and abuse prevention
- Redis-backed limits per IP, user, device and phone (see API_SPECIFICATION §3).
- Login abuse: per-IP limits on starting and completing Telegram logins; single-use, short-lived states. No SMS, so no SMS pumping cost.
- App integrity: Google Play Integrity API and Apple App Attest for guest creation, AI and leaderboard submissions (Phase 10).
- Duel scores, clocks and ratings are computed on the server; other players see a generated nickname, never a name or number (`DUELS.md`).
- Leaderboards accept only server-computed XP; client-submitted scores are never trusted.

## 6. Data protection and privacy
- TLS 1.2+ everywhere; HSTS; no cleartext traffic in `staging`/`beta`/`production` builds (Android cleartext disabled, iOS ATS on). The only exception is local development — see §16.
- PostgreSQL and object storage encrypted at rest; backups encrypted.
- Personal data inventory: phone number, display name (optional), region (optional), device info, learning history, purchase records. **No** location tracking, contacts, or advertising ID in MVP.
- Personal data hosted per Uzbek personal-data law (localization) — **legal confirmation required (PRD D-06).**
- Account deletion: in-app request → re-auth → 7-day grace → hard delete/anonymization of personal data; financial records kept only as legally required, pseudonymized.
- Data export (`/me/export`) in JSON.
- Logs: no OTPs, tokens, phone numbers in plaintext (structlog redaction processor + tests).

## 7. Secret management
- Local: `.env` files (git-ignored) generated from `.env.example`.
- CI: GitHub Actions encrypted secrets / OIDC to the cloud provider, environment protection rules for `production`.
- Production: provider secret manager or Docker/K8s secrets; never baked into images. Rotation runbook per secret (JWT keys 90 days, DB passwords 180 days, provider keys on staff change).
- Content-pack keys: offline **root key** (two custodians, hardware token/air-gapped) certifies online **pack-signing keys** held in the cloud KMS/secret manager; only root **public** keys ship in the app. Rotation every 6 months, revocation lists, rollback protection — `ARCHITECTURE.md §4.3.2`.

## 8. Mobile-specific (MASVS)
- Release builds: R8/ProGuard obfuscation, `debuggable=false`, no logging of sensitive data, `android:allowBackup` restricted for token storage.
- Content pack: certificate chain, signature, SHA-256, channel, `minimum_app_version`, monotonic `pack_version` (rollback protection), expiry and revocation checked before use.
- The guest limits (`GuestAccess`, PRD D-13) are a product rule enforced in the app only: the content pack is on the device, so a modified app can open everything. Anything of value on the server (sync, rated play, purchases) must keep checking the account itself.
- No WebViews loading remote content in MVP.
- Root/jailbreak detection: informational only (do not block learning), but disables purchases restore anomalies flags server-side.
- Certificate pinning: evaluated in Phase 10 (risk: bricking on rotation; mitigate with backup pins).

## 9. Payments
- Purchases (non-renewing passes) verified only server-side: Google Play Developer API (`purchases.products`, then acknowledge/consume) and App Store Server API; refund/voided-purchase notifications verified; idempotent processing by order/transaction id; entitlements (pass expiry) derived from verified state only.

## 10. AI-specific
- Prompt-injection resilience: user text never in system role, retrieved chunks quoted and delimited, output schema-validated, citations checked against retrieved IDs.
- Per-user quotas + global budget kill-switch.
- No personal data sent to LLM providers (only question/rule text and language). Provider data-retention settings reviewed (D-08).

## 11. Audit logging
- Append-only `audit_event` for: login, token reuse detection, role changes, content publish/archive, imports, entitlement changes, data export/deletion, admin actions. DB role has INSERT-only privilege.

## 12. Supply chain and CI security
- Dependabot/Renovate; `pip-audit`, `osv-scanner` (Dart + Python), Trivy for images, `gitleaks`, Bandit (Python SAST), `dart analyze` with strict rules. Pinned dependencies with hashes (`uv`/`pip-tools` lockfile).
- Branch protection on `main`: PR required, CI green, PO approval for merge, no force-push.
- GitHub Actions pinned by commit SHA, minimal `permissions:`.

## 13. Backup and recovery
- PostgreSQL: daily full + continuous WAL archiving (PITR), 30-day retention, encrypted, stored in a second location. RPO ≤ 24 h (target ≤ 15 min with WAL), RTO ≤ 4 h.
- Quarterly restore drill with documented results in `docs/DEPLOYMENT.md`.

## 14. Security testing
- Automated: authz matrix tests (every role × endpoint), IDOR tests, rate-limit tests, JWT tamper/expiry/reuse tests, input fuzzing on importers, OWASP ZAP baseline scan against staging in CI (Phase 5+).
- Manual: security review checklist per phase; external penetration test before public launch (Phase 10).

## 15. Release gates (correction 10)

Minimum security and privacy controls are **moved before any external release**, not left to Phase 10.

### Gate G1 — before the closed beta (any build given to people outside the team)
The AI items apply when AI is switched on; the MVP ships without AI (PO decision 2026-12-27).
- [ ] No secrets in repo/history (gitleaks clean); secrets in a secret manager; release keystore outside Git.
- [ ] HTTPS-only builds (cleartext check in CI passes); `manage.py check --deploy` clean.
- [x] Auth: Telegram login (state single use, binding, ID token checks), JWT expiry, refresh rotation + reuse detection tested (Phase 5).
- [ ] Telegram login works on a real phone against the public server. Without it the guest limits (on in staging and production builds) lock everyone out of most of the app.
- [x] Authorization matrix tests for every endpoint × role: 0 failures; IDOR tests pass (Phase 5; cross-user sync/export tests).
- [ ] Rate limits on login, AI and sync endpoints active; AI spend caps configured. (Login and sync limits: done in Phase 5.)
- [ ] Content packs signed; tamper, rollback, expiry and revocation tests pass; beta build refuses synthetic packs. (Tests: done, including downloaded packs in Phase 5b. Open: the offline root-key ceremony.)
- [ ] PII redaction in logs/Sentry verified by tests; analytics props allow-listed. (Logs: done in Phase 5, `test_redaction.py`; Sentry/analytics not added yet.)
- [ ] Privacy policy + beta terms published (uz/ru); in-app account and data deletion works end-to-end. (Drafts for legal review: `legal/`; deletion: done in Phase 5.)
- [ ] Personal data hosted per D-06 (or legal sign-off for the beta hosting arrangement).
- [ ] Dependency and container scans: no unresolved High/Critical.
- [ ] Encrypted backups configured and one restore test performed.
- [ ] OWASP ZAP baseline on staging: no High findings.
- [ ] AI: no provider key in the APK (automated scan); unreviewed AI output labelled.

### Gate G2 — before the commercial release
Everything in G1, plus: external penetration test with all High/Critical fixed; Play Integrity / App Attest enforced on sensitive endpoints; server-side purchase verification and webhook tests; WCAG 2.2 AA audit; incident-response and key-compromise runbooks rehearsed; data-processing agreements with SMS, AI, Sentry and FCM providers; quarterly restore drill on schedule.

### Phase 5b review: content updates and search
- Pack endpoints are public and read-only: signed files and public metadata only, per-IP limits (`content`, `content_download`), channel allow-list; the file path is built from database rows, never from the request.
- The app does not trust the server or the network: 64 MB cap and the size in the signed manifest apply during the download; the full signature chain is checked before a pack is kept and again before it is opened; version floors for packs and revocation lists stop rollback.
- A pack is swapped only at app start. An interrupted write fails verification and the previous or bundled copy is used.
- Search text goes to SQLite as a bound parameter built from letters and digits only, so FTS5 syntax cannot be injected. Search words are not stored or sent.
- `saved.<uuid>` is validated on the server (canonical UUID, existing question); it is personal data and is covered by export and deletion.
- Residual risk: a server that hides new packs or revocations cannot be detected offline; pack expiry (banner) limits it.

## 16. Local development HTTP exceptions (correction 8)
- Allowed only in the `dev` flavour / `settings/dev.py`, only to `localhost`, `127.0.0.1`, `10.0.2.2` (Android emulator) and the iOS simulator's local network.
- Implemented through flavour-specific resources (`android/app/src/dev/…/network_security_config.xml`, Debug-dev Info.plist) — never by relaxing the shared/main configuration.
- CI fails if a non-dev build contains a cleartext exception, `NSAllowsArbitraryLoads`, an `http://` API base URL, or if `check --deploy` reports warnings for production settings.
- Dev settings must not be importable in staging/production containers (`DJANGO_SETTINGS_MODULE` is validated at start-up).

## 17. Vulnerability reporting
Report privately to the project owner (contact to be added in `SECURITY` policy on GitHub before public release). Do not open public issues for vulnerabilities.
