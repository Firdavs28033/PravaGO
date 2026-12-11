# PravaGO — Monetization

Status: **Phase 0, v0.2** (2026-12-11). All limits and prices are **server-side configuration** (`billing_plan.features`), not hard-coded in the app. Implementation: Phase 8 (B2B: Phase 9, deferred).

## 0. Release stages (D-07, consistent with PRD §4 and ROADMAP)
| Stage | Monetization |
|---|---|
| Internal alpha | none |
| **Closed beta (MVP)** | **Free for all testers.** No ads, no purchases. Limits below may be simulated with a feature flag to measure behaviour, but nothing is sold. |
| **Commercial release** | Free + Premium (Phase 8 must be complete and pass Gate G2). No advertising in MVP (D-M3); ads at commercial release only if the PO decides so later — currently not planned. |
| Post-launch | B2B school plans (Phase 9, deferred) |

## 1. Plans

| Capability | Free | Premium | B2B (school seat) |
|---|---|---|---|
| Topic practice tests | ✅ limited (proposal: 3 topic tests/day, all topics) | ✅ unlimited | ✅ unlimited |
| Exam tickets | ✅ first N tickets (proposal: 10) | ✅ all | ✅ all |
| Exam simulator | ✅ 1/day | ✅ unlimited | ✅ unlimited |
| Mistakes review + spaced repetition | ✅ | ✅ | ✅ |
| 14-day learning plan | ✅ basic (daily tasks) | ✅ advanced (adaptive, exam-date aware) | ✅ advanced + instructor assignments |
| AI explanations | 3/day (proposal) | 30/day fair use (proposal) | 30/day |
| Signs encyclopedia | ✅ | ✅ | ✅ |
| Statistics | basic | advanced (topic trends, readiness history) | advanced + shared with instructor |
| Interactive traffic scenarios (ship before commercial release, D-DS-6) | preview (1–2) | ✅ all | ✅ all |
| Offline content | core text content | full incl. media packs | full |
| Advertisements | **none** (D-M3) | none | none |

## 2. Prices (D-12: proposed by PO, 2026-12-11; final confirmation before Phase 8)

| Period | Price | Shown discount |
|---|---|---|
| 1 month | 29 900 soʻm | — |
| 3 months | 59 900 soʻm | −32 % (as shown in reference; computed: 1 − 59 900 / 89 700 ≈ 33 %) |
| 6 months | 89 900 soʻm | −50 % (computed: 1 − 89 900 / 179 400 ≈ 50 %) |

> The 3-month badge in the reference says "−32 %" while the arithmetic gives ≈ 33 %. Badges will be **computed from prices** at runtime so they are always accurate. Open item O-09 / D-M1.

Store prices must use the price tiers available in each store for UZS; final amounts may differ slightly — verify in Play Console / App Store Connect.

## 3. Payment channels
- **In-app (consumers):** Google Play Billing and Apple In-App Purchase (auto-renewable subscriptions) — required by store policies for digital content. Server-side verification only.
- **B2B (schools):** invoice / bank transfer or local payment providers (e.g., Click, Payme) **on the web dashboard**, not inside the mobile app. Store policy and local law review required.
- **Risk:** availability of Google Play merchant payouts and Apple payouts for Uzbek legal entities, and local card support for store billing, **must be verified** before Phase 8 (D-M2). If unavailable, an alternative (e.g., foreign legal entity, or B2B-only monetization at launch) is needed.

## 4. Other mechanics
- **Free trial:** 3-day trial on first subscription (configurable), store-managed.
- **Referral:** inviter and invitee each get +7 days Premium (as shown in the reference profile menu "Doʻstni taklif qilish · +7 kun Premium") after the invitee completes onboarding and 20 answered questions; fraud controls (device + phone uniqueness, caps per month).
- **Promo codes:** server-managed, single/multi-use, expiry, audit-logged.
- **Grace period / account hold:** honour store states; Premium features degrade gracefully, user data never deleted.

## 5. Fair-use and cost guardrails
- AI cost per Premium user/month must stay below a target share of net revenue (proposal: ≤ 15 %); monitored via `ai_request.cost_micro_usd`.
- Global monthly AI budget cap with automatic fallback to reviewed/static explanations.

## 6. Decisions for PO
| ID | Question |
|---|---|
| D-M1 | Prices proposed by PO (D-12); discount display still open (O-09). |
| D-M2 | Legal entity and store payout setup in Uzbekistan — open (O-06). |
| D-M3 | ✅ Decided: no advertising in MVP. |
| D-M4 | Free-tier limits above — **deferred until beta metrics** (PO, 2026-12-11). |
| D-M5 | B2B pricing (per seat per month vs per group package) — **deferred until beta metrics**. |
