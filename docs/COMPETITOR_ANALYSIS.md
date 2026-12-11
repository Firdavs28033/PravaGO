# PravaGO — Competitor Analysis

Status: **Phase 0, v0.2** (2026-12-11) — 8 PO-supplied screenshots analysed. Purpose: competitive research only. We do **not** copy competitors' content, code, illustrations, branding or interfaces.

## 0. Evidence levels (read first)

| Level | Meaning |
|---|---|
| **S — Screenshot-confirmed** | Seen in the 8 screenshots supplied by the Product Owner on 2026-12-11 (4 AvtoPilot, 4 Yodla). Confirms that an entry point/UI exists, **not** that the feature works well. |
| **L — Public listing claim** | Stated by the developer on a public App Store listing (fetched 2026-12-11). A claim, not verified by us. |
| **U — Unknown / unverified** | Not seen anywhere; assumption or open question. |

No competitor app was installed or tested. The screenshots are **not committed to the repository** (third-party copyrighted UI); they are kept by the PO. Only our written observations are stored here. Ratings and review counts below are tiny samples and say little about real usage.

## 1. Competitors in scope (named by the PO)

### 1.1 AvtoPilot — "AvtoPilot: Prava test YHQ 2026" (iOS)
Source: public App Store listing via appshunter.io (https://appshunter.io/ios/app/avtopilot/id6759839061), fetched 2026-12-11.

| Attribute | Claim (level L) |
|---|---|
| Released / last update | 08.03.2026 / 04.11.2026 (v1.16.2) |
| Content | "131 exam tickets", ~1 309–1 318 questions |
| Exam simulation | 20 questions, 18 correct to pass |
| Interactive | "3D visualization of traffic scenarios" |
| Languages | Explanations in Uzbek Latin, Uzbek Cyrillic, Russian |
| AI | "AI-based identification of weak points" |
| Social | Multiplayer battle mode |
| Other | Offline access, ad-free, repetition system, side-by-side comparison of similar questions |
| Pricing | Free download; IAP $3.99–$9.99; e.g. $9.99 for 2 months Premium (US storefront) |
| Platforms | iOS 17.0+ (Android presence: U) |
| Ratings | 6 ratings (too few to interpret) |

### 1.2 Yodla — "Yodla: Prava Imtihon YHQ 2026" (iOS)
Source: App Store listing https://apps.apple.com/us/app/id6748110096 (stored copy dated 2026-11-25).

| Attribute | Claim (level L) |
|---|---|
| Last update | v3.0.6, "Nov 13" |
| Content | "60+ exam tickets", "practice with real exam questions", "up-to-date question database based on official exams" |
| Modes | Marathon mode, mock exams, road signs **and fines**, video lessons, progress tracking |
| Explanations | "Detailed explanations for every answer" |
| Languages | Uzbek, Russian, English |
| Other | Offline access, regular content updates |
| Pricing | Free download; IAP monthly $4.99, quarterly $11.99, semi-annual $19.99 (US storefront) |
| Platforms | iOS 15.1+ (Android presence: U) |
| Ratings | 4.7 from 15 ratings |

### 1.3 Other apps seen in search results (not analysed)
Several other Uzbek driving-theory apps exist on the App Store (e.g. "AvtoTest", "Prava UZ", "Emyat", "Avto Test PRO"). The market is crowded; differentiation cannot rest on "has tickets and an exam mode".

## 1A. Screenshot observations (level S, 2026-12-11)

### AvtoPilot (screenshots show it running as a **Telegram Mini App** inside a Telegram bot, with "Download on the App Store / Google Play" badges → it has a Telegram Mini App plus native apps)
| # | Screen | Observed |
|---|---|---|
| AP-1 | Telegram bot messages | Bot announces for all users: "AI Takrorlash — 20 ta savol", similar questions **side by side with the difference highlighted in yellow**, "Zaif savollaringiz" (all your mistakes in one place). Price message (4 Nov): Premium was halved in October; "until end of 7 November" **19 500 soʻm / 14 days (then 39 000)**, **39 500 / 1 month (then 79 000)**, **49 500 / 2 months (then 99 000)**; Premium = unlimited practice, AI analysis and explanations, weak-topic practice. Deadline-driven urgency messaging. |
| AP-2 | Statistics | **Entire statistics screen is behind a "Premium kerak" paywall** (blurred values: streak, accuracy %, answered count, "Taxminiy tugash"). Bottom navigation: Oʻrganish · Statistika · Sozlamalar · Premium (4 tabs, dark theme). |
| AP-3 | Practice list | Zaif savollaringiz (Premium), **AI Takrorlash "Bugun 49 ta takrorlash kerak"** (Premium), **Tartibga soluvchi 3D — "Ishoralarni 3D da oʻrgan"** (Premium), **Battle — "5 kishiga qarshi oʻynang"**, Imtihon rejimi "20 ta savol, haqiqiy imtihon", Biletlar **"132 bilet, 1318 savol"**, Kategoriyalar (by topic), **Shpargalka "Tezliklar, masofalar, oʻlchamlar"**. |
| AP-4 | Home | "Sunʼiy intellekt koʻrsatgich — AI powered": 49/1318 (3.7 %), "Oʻzlashtirilgan 19 · Oʻrganilmoqda 30", **"Muntazam oʻqisangiz 2.1 oyda tayyor"** (time-to-ready estimate), weak questions card, list of modes. |

### Yodla
| # | Screen | Observed |
|---|---|---|
| YD-1 | Statistics | Tabs Biletlar / Imtihonlar / Mavzular; "Bu hafta 9 savol" mini bar chart; counters Boshlangan/Toʻgʻri/Notoʻgʻri **show 0/0/0 while the weekly card shows 9 questions** (possible inconsistency); per-ticket progress rings; delete-stats button. Statistics appear free. Bottom navigation: **5 tabs** Bosh sahifa · Statistika · Xaritam · Saqlangan · Profil (light theme). |
| YD-2 | "Mening xaritam" | Road-style learning map: "LVL 6", "5 / 43 bosqich tugatildi 12 %", nodes per topic (Kirish videosi, Umumiy qoidalar, sign groups, markings, svetofor…), **future nodes locked** (padlocks). |
| YD-3 | Home | Avatar, streak, **question search**, friends, notifications (18), **Videodarslar 6/45 dars**, **AI Monitoring 4 %** ring, tiles Biletlar · Mavzular · **Qopqonli savollar** · Imtihon · Marafon · Xatolarim (8), **Avtodrom 3D**, **Duel**; promo **"AKSIYA 50 % Pro obuna chegirmada" with a running countdown (03:26:54)**; banner **"100 % … nazariy qismidan oʻtishingizga KAFOLAT BERAMIZ"** next to an image styled like a national driving licence. Dense home screen (≈ 14 entry points). |
| YD-4 | Profile drawer | PRO upsell, **referral "Doʻstlarni taklif qiling — 30 000 soʻmgacha"**, "Natijalarimiz" (students who passed), language, night mode, **Oflayn rejim**, support, rate, share, **"Kimlar jangga chaqira oladi — Hamma"** (battle privacy setting), about. |

### Key takeaways from the screenshots
1. Both apps already ship most "advanced" ideas as entry points: AI repetition/monitoring, 3D gestures (AP), Avtodrom 3D (YD), battles/duels, trap/similar questions, learning map (YD), video lessons (YD), Telegram Mini App (AP), referral (YD). **Parity is not a differentiator; quality, trust and learning outcomes must be.**
2. **Monetization tactics observed:** statistics fully paywalled (AP); deadline-based "price goes back up" messaging (AP); countdown timer + 50 % discount + "100 % guarantee" (YD). PravaGO's transparency rules (MONETIZATION §7) are a deliberate contrast and a trust advantage — and a guarantee claim may carry consumer-protection risk for them (legal assessment not done).
3. **Readiness:** AP shows a time-to-ready ("2.1 oyda tayyor"); YD shows a bare "AI Monitoring 4 %". Neither shows what the number means or how confident it is.
4. **Learning map:** YD locks future topics; PravaGO keeps every topic open (PO requirement) and recommends instead.
5. **Navigation:** AP puts Premium as a whole tab; YD uses 5 tabs and a crowded home. PravaGO keeps the approved 4 tabs and a focused home (`PRODUCT_DIFFERENTIATION.md §3`).
6. Content size claims: AP "1318 questions"; whether either holds a licence to the official bank is unknown (U).
7. Prices in UZS (AP regular): 39 000 / 14 d, 79 000 / 1 mo, 99 000 / 2 mo; promo 19 500 / 39 500 / 49 500. Yodla's UZS prices: not visible (U).

## 2. What the listings suggest (interpretation)

1. **Table stakes** (both competitors claim them): tickets, exam simulation, marathon/all-questions mode, road signs, explanations, offline mode, progress tracking, 3 languages. PravaGO must match these in P0.
2. **AvtoPilot already claims (and screenshots confirm) 3D controller gestures, AI repetition, weak questions, battles and similar-question comparison.** These are not unique to us; our edge must be **quality and trust**, not just presence.
3. **Both claim "real"/"official" exam questions.** The official theory questions are approved by the Ministry of Internal Affairs (`LEGAL_REFERENCES.md`, L2 item 20¹). Whether competitors hold a licence is **U**. PravaGO will not make such claims without a licence (CONTENT_POLICY). This is both a constraint (smaller initial bank) and a positioning opportunity (legally clean, cited content).
4. **Prices** are low (≈ $4–10 for 1–2 months on the US storefront; regional UZS prices: U). Our proposed prices must stay in this band (MONETIZATION).
5. Neither listing nor screenshot shows: rule citations per answer, an AI mentor dialogue, voice, explainable plans ("why this task"), accessibility features, privacy controls beyond battle invitations, driving-school tools (all **U**).

## 3. Gaps we can target (hypotheses to validate)

| Gap hypothesis | Why it may matter | How we validate |
|---|---|---|
| **Cited, verified explanations** (rule clause + version) | Trust; rules change often (13+ amendments to VM 172 since 2022) | Beta survey + "was this helpful" rate |
| **Explainable personal plan** with "why this task" | Competitors claim weak-point detection, not a transparent plan | Plan completion, D7 retention |
| **Interactive Traffic Lab reviewed by instructors** | AvtoPilot claims 3D visuals; quality/accuracy unknown | Scenario success rate, instructor review |
| **Honest readiness estimate + honest pricing** | Users distrust guarantees and fake discounts | Conversion with zero dark patterns |
| **Accessibility + low-end performance** | AvtoPilot requires iOS 17; Android/low-end quality unknown | Cold start and frame metrics on 2 GB device |
| **Privacy** (guest mode, minimal data) | Few apps state it | Store data-safety section |
| **Telegram Mini App funnel** | AvtoPilot already runs one (S); parity needed, plus better account sync | Mini App → app install conversion |

## 4. Rules for further competitor research
- Use only public information or screenshots supplied by the PO; record the source and date for every claim.
- Never decompile, scrape, or copy question text, images, animations, UI layouts, names or marketing copy.
- Screenshots are kept outside the repository; only observations are recorded. New screenshots → add an observation row with date and level S.
