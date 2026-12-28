# PravaGO — Feature Matrix

Status: **Phase 0, v0.2** (2026-12-11). Classification proposed by engineering; **PO approval requested**. Competitor columns updated from 8 screenshots. Measurable advantages: `COMPETITIVE_ADVANTAGES.md`.

## Legend
- **Priority:** **P0** essential MVP (closed beta) · **P1** commercial-launch differentiator · **P2** advanced post-launch.
- **Complexity** (engineering effort incl. tests): **S** ≤ 3 days · **M** 1–2 weeks · **L** 3–5 weeks · **XL** > 5 weeks or a separate team.
- **Ops cost** (recurring): **0** none beyond base infra · **$** small (storage/CPU) · **$$** usage-based third party (AI, SMS, push at scale) · **$$$** significant (real-time infra, 3D content production, video).
- **Competitors** (see `COMPETITOR_ANALYSIS.md`): **S** = seen in PO screenshots (entry point exists; quality unknown) · **L** = claimed in public listing only · **U** = unknown/unverified.
- AP = AvtoPilot, YD = Yodla.

## 1. Practice modes

| Feature | Pri | Phase | Cx | Ops | Depends on | AP | YD |
|---|---|---|---|---|---|---|---|
| Topic tests | P0 | 2 | M | 0 | Content bank | S (Kategoriyalar) | S (Mavzular) |
| Tickets ("Biletlar") | P0 | 2 | S | 0 | Ticket sets from original/licensed content | S (132 bilet) | S |
| Exam simulator (B, A1 configs) | P0 | 3 | M | 0 | ExamConfig | S | S |
| Marathon mode (all questions) | P0 | 2 | S | 0 | — | U | S |
| Incorrect answers review | P0 | 2 | S | 0 | — | S (Premium) | S (Xatolarim) |
| Saved (bookmarked) questions | P0 | 2 | S | 0 | — | U | S (Saqlangan tab) |
| Five-minute practice | P0 | 4 | S | 0 | Adaptive selector | U | U |
| Difficult questions (global error rate) | P1 | 5 | S | $ | Server aggregates | U | U |
| Confusing questions (user's repeated confusions) | P1 | 4 | M | 0 | Mistake classifier | U | S ("Qopqonli savollar", generic) |
| Similar question comparison (wording diff + why answers differ) | P1 | 4 | M | 0 | Editor-linked "similar" pairs + reviewed contrast note | S (diff highlighted yellow) | U |
| Smart flashcards | P1 | 4 | M | 0 | SRS | U | U |
| Examination replay | P1 | 3 | S | 0 | Stored attempts per revision | U | U |
| Daily challenges | P1 | 7 | M | $ | Server-validated scoring | U | U |

## 2. Smart Learning Engine (`SMART_LEARNING_ENGINE.md`)

| Feature | Pri | Phase | Cx | Ops | Depends on | AP | YD |
|---|---|---|---|---|---|---|---|
| Spaced repetition + daily review queue | P0 | 4 | M | 0 | — | S ("AI Takrorlash", Premium) | U |
| Topic mastery | P0 | 4 | M | 0 | Topic taxonomy | U | U |
| Adaptive question selection | P0 | 4 | M | 0 | Mastery, SRS | U | U |
| Repeated-mistake detection | P0 | 4 | S | 0 | Attempt history | U | U |
| Explainable recommendations ("why this task") | P0 | 4 | S | 0 | Reason codes | U | U |
| Personalized 14-day plan | P0 | 4 | M | 0 | All above | U | U |
| Readiness **estimate** (configurable, never a guarantee) | P0 | 3/4 | M | 0 | ExamConfig, mastery | S ("2.1 oyda tayyor") | S ("AI Monitoring 4 %") |
| Forgetting-curve estimation (per-user retention model) | P1 | 4→5 | M | 0 | ≥ beta data to calibrate | U | U |
| Difficulty progression | P1 | 4 | S | 0 | Calibrated difficulty | U | U |
| Mistake classification (e.g. sign confusion, priority, misread) | P1 | 4 | M | 0 | Editor-tagged distractor types | U | U |
| 30-day plan | P1 | 4 | S | 0 | 14-day plan generator | U | U |

## 3. AI Mentor (`ARCHITECTURE.md §7`)

| Feature | Pri | Phase | Cx | Ops | Depends on | AP | YD |
|---|---|---|---|---|---|---|---|
| Reviewed explanation of every option (offline) | P0 | 2 | M | 0 | Editorial team | U | L ("every answer") |
| Verified rule citations | P0 | 2/6 | M | 0 | Knowledge base (VM 172/2022) | U | U |
| AI text explanations (grounded, cached, quota) | P1 (moved from P0 on 2026-12-27) | 6 | L | $$ | LLM provider, RAG | L (weak points) | U |
| Follow-up questions (text chat) | P1 (moved from P0 on 2026-12-27) | 6 | M | $$ | Same | U | U |
| Personalized explanations (uses user's mistake history) | P1 | 6 | M | $$ | Learning engine | U | U |
| Similar practice questions (**retrieved from reviewed bank**, not generated) | P1 | 6 | S | $ | Embeddings over questions | U | U |
| Voice interaction (STT/TTS) uz/ru | P2 | post | L | $$ | Uzbek STT/TTS quality evaluation | U | U |
| AI budget controls + caching | P1 (moved from P0 on 2026-12-27) | 6 | M | 0 | — | U | U |

## 4. Journey (road-style learning map)

| Feature | Pri | Phase | Cx | Ops | Depends on | AP | YD |
|---|---|---|---|---|---|---|---|
| Original road-style map with topic milestones, completed/upcoming lessons | P1 | 4 | M | 0 | Original illustration set | U | S (locked nodes, levels) |
| Personalized routes + adaptive review checkpoints | P1 | 4 | M | 0 | Learning engine | U | U |
| Daily objectives | P0 (inside 14-day plan) | 4 | S | 0 | Plan | U | U |
| Final mock examination milestone | P1 | 4 | S | 0 | Simulator | U | U |
| **No hard locks**: every topic stays accessible; the map recommends, it does not gate | P1 | 4 | — | — | PO requirement | — | — |

## 5. Traffic Lab (`INTERACTIVE_SIMULATOR.md`)

| Feature | Pri | Phase | Cx | Ops | Depends on | AP | YD |
|---|---|---|---|---|---|---|---|
| Data-driven 2D/3D-style scenario engine | P1 | 7 | L | 0 | Flutter (CustomPainter/Flame) | L ("3D visualization") | U |
| Intersections, priority rules, driving order | P1 | 7 | M per 10 scenarios | $ (instructor review) | Engine + instructor review | L | U |
| Traffic-light and road-sign scenarios | P1 | 7 | M | $ | Engine | U | U |
| Traffic-controller gestures (animated) | P1 | 7 | M | $ | Original animation | S ("3D", Premium) | U |
| Vehicle movement animation + replay with explanation | P1 | 7 | M | 0 | Engine | U | U |

## 6. Drive 3D (separate advanced module)

| Feature | Pri | Phase | Cx | Ops | Depends on | AP | YD |
|---|---|---|---|---|---|---|---|
| Parallel/reverse parking, garage, hill start, slalom, emergency braking, vehicle dimensions, practical-exam scenarios — **2.5D with Flame first (O-11)**; full 3D separate | P2 | separate track after commercial launch | XL | $$$ (3D assets, devices) | Engine choice spike (`INTERACTIVE_SIMULATOR.md §5`) | U | S ("Avtodrom 3D" entry; content U) |

## 7. Arena

| Feature | Pri | Phase | Cx | Ops | Depends on | AP | YD |
|---|---|---|---|---|---|---|---|
| XP, levels, achievements | P1 | 7 | M | 0 | Server-side XP ledger | U | U |
| Regional leaderboards (opt-in region) | P1 | 7 | M | $ | Anti-cheat | U | U |
| Asynchronous friend challenge (same 10 questions, compare scores) | P1 | 7 | M | $ | Invite links | U | U |
| Rated 1v1 duels, live or within 48 h (built, `DUELS.md`) | P1 | early | L | $ | Account, server | S | S |
| Duels against a labelled bot, unrated (built, `DUELS.md` §2.1) | P1 | early | S | 0 | Content pack | U | U |
| Private rooms | P2 | post | M | $ | Duels | S (Battle, 5 players) | S (Duel; invite privacy setting) |
| Weekly tournaments | P2 | post | M | $ | Anti-cheat, moderation | U | U |
| Server-side score validation + anti-cheat | P1 (with XP) | 7 | M | 0 | — | U | U |

## 8. Knowledge Center

| Feature | Pri | Phase | Cx | Ops | Depends on | AP | YD |
|---|---|---|---|---|---|---|---|
| Traffic signs encyclopedia | P0 | 2 | M | 0 | Original sign artwork | U | U |
| Verified traffic legislation (rules text, searchable) | P0 | 2/6 | M | 0 | VM 172/2022 import, legal OK to republish (O-06) | U | U |
| Road markings, speed limits, controller gestures | P1 | 5 | M | 0 | Editorial | U | U |
| Searchable cheat sheets | P1 | 5 | S | 0 | Editorial | S (Shpargalka) | U |
| Stopping distances, vehicle dimensions | P1 | 5 | S | 0 | Verified sources | S (in Shpargalka) | U |
| Fines information | P2 | post | S | 0 | Administrative Code source, frequent changes | U | L |
| First aid | P2 | post | M | 0 | **Medical reviewer required** | U | U |
| Original video lessons | P2 | post | L | $$$ (production) | Video team | U | S (45 lessons) |
| Official rule-update monitoring (lex.uz change check → editorial alert) | P0 manual monthly; P1 automated | 2 / 6 | S | $ | Server with access to lex.uz | U | L ("regular updates") |

## 9. Intelligence (analytics)

| Feature | Pri | Phase | Cx | Ops | Depends on | AP | YD |
|---|---|---|---|---|---|---|---|
| Totals, accuracy trend, topic mastery, daily/weekly activity, exam history | P0 (free) | 3 | M | 0 | — | S (**Premium-locked**) | S (free) |
| Weak-topic analysis, repeated-mistake patterns, recommendations | P1 (Premium "advanced") | 4 | M | 0 | Engine | L (weak points) | U |
| Estimated readiness with confidence band | P0 | 3/4 | S | 0 | — | U | U |

## 10. Telegram Mini App

| Feature | Pri | Phase | Cx | Ops | Depends on | AP | YD |
|---|---|---|---|---|---|---|---|
| **P1-lite (O-10):** lightweight quizzes, daily challenges, referral links, Android app promotion | P1-lite | after closed beta, before commercial launch | L | $ | Backend auth, Telegram initData validation, web build (Flutter Web or lightweight web) | S (Mini App + bot) | U |
| Full account/progress sync, advanced features | P2 | post | M | $ | Accounts (Phase 5) | U | U |
| Payments inside the Mini App | P2 | post | M | $$ | Telegram payment policy review | U | U |

## 11. Platform, trust and monetization

| Feature | Pri | Phase | Cx | Ops | Depends on |
|---|---|---|---|---|---|
| Limited guest mode (3 topics, 3 tickets), full offline use when signed in, 3 languages, light/dark, accessibility | P0 | 1–2 | M | 0 | — |
| Accounts (SMS OTP) + sync | P0 | 5 | L | $$ (SMS) | SMS vendor (O-01) |
| Premium passes (non-renewing, 14/30/60 d, Model B) | P1 | 8 | L | store fees | Store accounts (O-06b) |
| Referral (Premium days, not cash; YD offers "30 000 soʻmgacha" — S) | P1 | 8 | M | 0 | Anti-fraud |
| Driving-school dashboard | P2 (deferred, D-10) | 9 | L | $ | — |

## 12. Summary by priority

| Priority | Count (approx.) | Release |
|---|---|---|
| P0 | ~30 items | Closed beta (Phases 1–5 + 5b) |
| P1 | ~30 items | Commercial launch (Phases 7, 8, 10 plus P1 items in 3–6) |
| P2 | ~12 items | After commercial launch |

**Scope guard:** P1 items added to Phases 3–6 must not delay the closed beta; if a phase overruns, its P1 items move to a "P1 hardening" slot before the commercial release instead of blocking the beta.
