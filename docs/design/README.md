# Approved UI/UX design reference

| File | Status | Approved by | Date | SHA-256 |
|---|---|---|---|---|
| `pravago-ui-reference-v1.png` (1536×1024) | **Approved — primary visual standard** | Product Owner (Fedya) | 2026-12-11 | `5aada1cf8d7f47d9630bb7e9186918449e68206f3b9f05254918da1253b7832a` |

Rules (from the Product Owner, 2026-12-11):

1. This reference is the main visual standard for PravaGO. **For visual design questions it takes priority over the earlier master prompt.**
2. The design concept must not be changed without the Product Owner's written approval. Proposed changes go through a design decision entry in `docs/DESIGN_SYSTEM.md §10` and must be approved before implementation. Decisions D-DS-1…7 were approved on 2026-12-11.
3. Features that must be preserved: blue-violet gradients, green accents, modern 3D car illustrations, rounded cards, interactive intersections, exam-readiness indicator, premium interface, Uzbek-language navigation.

The reference is a single raster mock-up (not a Figma file). Exact spacing, radii, shadows and gradient stops in `DESIGN_SYSTEM.md` were **measured/estimated from the image** and must be confirmed during Phase 1 against rendered screens.

## Screen inventory (as shown in the reference)

| # | Screen (Uzbek label) | Purpose | Phase |
|---|---|---|---|
| S0 | Brand panel — "PravaGO · AI yordamida haydovchilik imtihoniga tayyorlaning" | Store/marketing art + feature list | 10 (store assets) |
| S1 | Onboarding — "Haydovchilik sari birinchi qadam!" + "Boshlash" | Welcome carousel (4 dots) | 1 |
| S2 | "Talablaringizni tanlang" — B / A / A1 toifa, "Qayta tayyorlanish" | Licence category & goal | 1–2 |
| S3 | "Boshlang'ich test" — ~5 daqiqa, 10 ta savol | Placement quiz intro | 2/4 |
| S4 | Home — "Salom, …", streak, "Imtihonga tayyorgarlik 72%", tiles Testlar / Biletlar / Imtihon / AI instruktor, "Bugungi vazifa" | Dashboard. Approved copy changes: readiness = labelled estimate (D-DS-3); "Biletlar" caption without "Rasmiy" (D-DS-4) | 1 (shell) → 3/4 (data) |
| S5 | Question — "Bilet 12 · Savol 4/20", timer, image, options, bookmark, "Keyingi" | Test / ticket player | 2 |
| S6 | "AI instruktor" chat — answer, explanation, rule ref ("Asos: YHQ, …"), sign card | AI explanation | 6 |
| S7 | "Interaktiv chorraha" — top-down intersection, arrow choices, "Tekshirish" | Interactive scenario — required before commercial launch (D-DS-6) | 7 |
| S8 | "Yo'l belgilari" — search, category chips, sign list | Signs encyclopedia | 2 |
| S9 | "Mening natijalarim" — tabs Umumiy/Mavzular/Dinamika, 72 % ring, totals, weekly bars | Progress analytics | 3 |
| S10 | "PravaGO Premium" — benefits, 1 / 3 / 6 oy plans, "Premium'ga o'tish" | Paywall | 8 |
| S11 | Profile — avatar, Premium badge, level / XP / achievements, menu | Profile | 1 (shell) → 7 |
| DS | "Dizayn tizimi" panel — colours, typography, components, bottom navigation, icons | Design tokens | 1 |
