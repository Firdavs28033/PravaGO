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
| Topic practice tests | ✅ useful basic practice (limits deferred until beta metrics, D-M4) | ✅ unlimited | ✅ unlimited |
| Exam tickets | ✅ first N tickets (proposal: 10) | ✅ all | ✅ all |
| Exam simulator | ✅ 1/day | ✅ unlimited | ✅ unlimited |
| Mistakes review + spaced repetition | ✅ | ✅ | ✅ |
| AI mentor | limited explanations | advanced mentor (follow-ups, personalised) under fair use | same |
| Traffic Lab | preview scenarios | all scenarios | all |
| 14-day learning plan | ✅ basic (daily tasks) | ✅ advanced (adaptive, exam-date aware) | ✅ advanced + instructor assignments |
| AI explanations | 3/day (proposal) | 30/day fair use (proposal) | 30/day |
| Signs encyclopedia | ✅ | ✅ | ✅ |
| Statistics | **basic always free** (totals, accuracy, topic mastery, exam history) | advanced (weak-topic analysis, mistake patterns, recommendations) | advanced + shared with instructor |
| Interactive traffic scenarios (ship before commercial release, D-DS-6) | preview (1–2) | ✅ all | ✅ all |
| Offline content | core text content | full incl. media packs | full |
| Advertisements | **none** (D-M3) | none | none |

## 2. Prices — **Model B selected as the initial pricing hypothesis (O-09, PO 2026-12-11)**

Model B (14 / 30 / 60-day **non-renewing access passes**) is the working hypothesis, subject to store-policy compatibility and unit-economics validation before Phase 8. Model A is kept only as a documented alternative. **PravaGO does not use auto-renewable subscriptions** unless the PO changes this decision.

### 2.1 Model A — earlier proposal (D-12), superseded alternative
| Period | Price | Per day | Saving vs monthly (computed) |
|---|---|---|---|
| 1 month (30 d) | 29 900 soʻm | ≈ 997 | — |
| 3 months (90 d) | 59 900 soʻm | ≈ 666 | ≈ 33 % (reference image shows "−32 %") |
| 6 months (180 d) | 89 900 soʻm | ≈ 499 | ≈ 50 % |

### 2.2 Model B — selected hypothesis (O-09): non-renewing access passes
| Period | Price | Per day | Saving vs 30-day pass (computed) |
|---|---|---|---|
| 14 days | 14 900 soʻm | ≈ 1 064 | — (costs ≈ 7 % more per day than 30 d) |
| 30 days | 29 900 soʻm | ≈ 997 | — |
| 60 days | 44 900 soʻm | ≈ 748 | ≈ 25 % vs 2 × 30 d (59 800) |

### 2.3 Differences
| Aspect | Model A | Model B |
|---|---|---|
| Fits typical exam-prep length (weeks, not months) | Partly | **Yes** |
| Entry price | 29 900 | **14 900** (lower barrier) |
| Longest option | 180 d at 89 900 | 60 d at 44 900 |
| Revenue per long-term user | Higher | Lower; may need re-purchase for retakes |
| Store product type | (would require auto-renewable subscriptions — not used) | **Non-renewing** passes (Apple non-renewing subscription; Google Play one-time product with server-tracked expiry) — no surprise renewals |
| Shared price point | 30 d = 29 900 in both | |
| Competitor band (`COMPETITOR_ANALYSIS.md`) | **AvtoPilot (screenshot, UZS):** regular 39 000 / 14 d, 79 000 / 1 mo, 99 000 / 2 mo; promo 19 500 / 39 500 / 49 500. Yodla: UZS prices not visible; US listing $4.99 / $11.99 / $19.99 (1/3/6 mo) | |

Model B is **below AvtoPilot's regular and promo prices** for every duration (14 d: 14 900 vs 19 500 promo / 39 000 regular). Being cheapest is not the goal; the risk is under-pricing content and AI costs — check unit economics in Phase 8.

**Next steps:** price-intent survey in the free closed beta (D-07); unit-economics check (store fees, AI and SMS cost per paying user) and store price-tier check for UZS before Phase 8.

## 3. Payment channels
- **In-app (consumers):** Google Play Billing (one-time products, server-tracked expiry) and, later, Apple In-App Purchase (non-renewing subscriptions) — store billing is required for digital content. Server-side verification only. Repeat purchases extend the expiry date.
- **B2B (schools):** invoice / bank transfer or local payment providers (e.g., Click, Payme) **on the web dashboard**, not inside the mobile app. Store policy and local law review required.
- **Risk:** availability of Google Play merchant payouts and Apple payouts for Uzbek legal entities, and local card support for store billing, **must be verified** before Phase 8 (D-M2). If unavailable, an alternative (e.g., foreign legal entity, or B2B-only monetization at launch) is needed.

## 4. Other mechanics
- **Free trial:** optional free days granted server-side; passes never auto-convert into paid periods.
- **Referral:** inviter and invitee each get +7 days Premium (as shown in the reference profile menu "Doʻstni taklif qilish · +7 kun Premium") after the invitee completes onboarding and 20 answered questions; fraud controls (device + phone uniqueness, caps per month).
- **Promo codes:** server-managed, single/multi-use, expiry, audit-logged.
- **Expiry:** when a pass ends, Premium features degrade gracefully with an in-app notice; user data is never deleted.

## 5. Fair-use and cost guardrails
- AI cost per Premium user/month must stay below a target share of net revenue (proposal: ≤ 15 %); monitored via `ai_request.cost_micro_usd`.
- Global monthly AI budget cap with automatic fallback to reviewed/static explanations.

## 6. Decisions for PO
| ID | Question |
|---|---|
| D-M1 | ✅ Model B selected as hypothesis (O-09); validate before Phase 8. |
| D-M2 | Legal entity and store payout setup in Uzbekistan — open (O-06). |
| D-M3 | ✅ Decided: no advertising in MVP. |
| D-M4 | Free-tier limits above — **deferred until beta metrics** (PO, 2026-12-11). |
| D-M5 | B2B pricing (per seat per month vs per group package) — **deferred until beta metrics**. |

## 7. Transparency rules (no dark patterns)
- No fake or resetting countdown timers; time-limited offers only with a real end date stored server-side.
- Discounts only versus a price that was actually charged for a meaningful period, or versus the computed per-day price of another current plan; badges computed from real prices.
- No "guaranteed pass", no "X % of users passed" without audited data.
- Paywall shows the total price, duration, whether it renews (Model B: never), and what stays free.
- Cancel/refund paths per store explained in Profile → Premium.
- Free users always keep: basic practice, basic statistics, road signs, mistake review, limited AI explanations, basic offline learning.
- Telegram Mini App payments (P2) only after reviewing Telegram's payment policy and store anti-steering rules.

## 8. Operational cost drivers
| Driver | Cost type | Control |
|---|---|---|
| LLM calls | per token | Reviewed offline explanations, shared caches, quotas, monthly budget cap |
| ~~SMS OTP~~ | — | Dropped 2026-12-17: sign-in uses the free Telegram login |
| Hosting in Uzbekistan | monthly | Modular monolith, right-sized VMs |
| Store fees | % of revenue (store-defined) | — |
| Content (authors, instructors, illustrators) | people cost | Largest real cost; plan with O-05 |
