# PravaGO — Product Differentiation

Status: **Phase 0, v0.2** (2026-12-11). Related: `COMPETITOR_ANALYSIS.md`, `FEATURE_MATRIX.md`, **`COMPETITIVE_ADVANTAGES.md` (24 measurable advantages)**.

## 1. Positioning
> **PravaGO — the trustworthy way to actually understand the rules.** Every answer explained and cited, a plan that says why, interactive practice, works offline on any phone, honest about readiness and price.

Screenshots confirm competitors already have tickets, exam mode, AI repetition/monitoring, 3D controller gestures (AvtoPilot), Avtodrom 3D and video lessons (Yodla), battles/duels, a learning map (Yodla, locked), a Telegram Mini App (AvtoPilot) and referral (Yodla). So PravaGO competes on **depth, accuracy, trust and quality**, not on feature count.

## 2. How we aim to win, per dimension (with measurable targets)

These are **hypotheses**; no superiority claim is made until beta measurements confirm them (`COMPETITIVE_ADVANTAGES.md`).

| Dimension | Our approach | Target / proof (measured from beta) |
|---|---|---|
| Learning effectiveness | SRS + forgetting curve, explainable plans, mistake classification | +20 pp median mastery after 14 days; plan task completion ≥ 60 % |
| UI/UX quality | Approved PravaGO design, uncluttered home (§3), Material 3 | Beta SUS score ≥ 80 |
| AI capabilities | Grounded mentor: option-by-option explanations with rule citations, follow-ups, personalised context; admits uncertainty | 0 fabricated citations in eval set; ≥ 95 % instructor-judged correct |
| Offline functionality | Full learning offline once signed in, signed content packs | All P0 learning features pass airplane-mode tests |
| Performance | Low-end-first engineering | Cold start ≤ 3 s, no jank > 32 ms on 2 GB device |
| Accessibility | WCAG 2.2 AA, text scale 200 %, screen readers, reduced motion | AA audit passed |
| Content accuracy | Original/licensed content, four-eyes review, rule versioning, lex.uz update monitoring | Every question cites a clause; update reviewed ≤ 14 days after an amendment |
| Personalization | Plans for 14/30 days, adaptive selection, Journey routes without locks | ≥ 70 % of beta users with a plan |
| Pricing transparency | Short non-renewing passes, real prices, no fake timers/discounts | 0 dark patterns (checklist in MONETIZATION §7) |
| User privacy | Trial without personal data (guest), data minimisation, deletion in-app, hosting in UZ | Store data-safety: no tracking, no ads ID |
| Interactive learning | Traffic Lab reviewed by instructors | ≥ 40 scenarios at commercial launch |

## 3. Information architecture (keeps the approved four tabs, avoids an overcrowded home)

| Tab | Contains |
|---|---|
| **Bosh sahifa** | Greeting + streak, readiness estimate card, **today's plan / "Bugungi vazifa"**, 4 tiles exactly as in the reference (Testlar · Biletlar · Imtihon · AI instruktor), one contextual card (e.g. "Yangi: Traffic Lab"). Nothing else. |
| **Oʻqish** | Journey map (entry), practice modes (topic tests, marathon, mistakes, saved, difficult, confusing, flashcards, 5-minute), Traffic Lab, Knowledge Center (signs, markings, gestures, cheat sheets, legislation) |
| **Statistika** | Intelligence: Umumiy / Mavzular / Dinamika tabs (as in reference), exam history and replay, weak topics |
| **Profil** | Account, Premium, XP/achievements, Arena entry (P1 async challenges), settings, language, referral, help |

Unimplemented features are hidden or shown disabled with "Tez kunda" (D-DS-6). This IA is a layout of existing approved screens, not a design-concept change; any new screen follows `DESIGN_SYSTEM.md`.

## 4. Things we deliberately do not do
- Claim "real/official exam questions" without a licence.
- Guarantee exam success, show fake countdowns or inflated "was" prices.
- Lock topics behind a map progression.
- Generate new exam questions with AI for production without editorial review.
- Ship ads in the MVP.
- Build microservices; everything stays in the modular monolith (Arena real-time uses Django Channels inside it, P2).

## 5. Key risks and trade-offs

| Risk / trade-off | Impact | Mitigation |
|---|---|---|
| Smaller initial question bank than competitors' "1 300+" claims | Users may perceive less content | Quality + explanations + Traffic Lab; scale authoring team (O-05); measure coverage of every rule chapter rather than count |
| Feature breadth (10 modules) vs time | MVP delay | P0/P1/P2 split; scope guard in FEATURE_MATRIX §12; Drive 3D and real-time Arena are P2 |
| AI cost | Margin | Reviewed offline explanations first, caching, quotas, budget kill-switch |
| Traffic Lab accuracy | Teaching wrong rules | Instructor review, rule citations, re-review on amendments |
| Telegram Mini App adds a second client | Maintenance | P2 by default; reuse backend + Flutter Web build; decision O-10 |
| Competitor feature parity (AvtoPilot claims many same features) | Weak differentiation | Compete on measured quality targets in §2; validate with beta |
| Legal uncertainty about republishing legislation text and competitors' content claims | Compliance | Legal review O-06; never copy question banks |

## 6. Acceptance criteria for this differentiation plan (validated in closed beta)
- Each §2 target has an instrumented metric by the end of Phase 5.
- Beta report compares targets vs actuals before the commercial-launch decision.
