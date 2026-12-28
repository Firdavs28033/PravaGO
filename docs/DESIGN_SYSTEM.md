# PravaGO — Design System

Status: **Phase 0, v0.3** (2026-12-11) — design decisions D-DS-1…7 recorded.
Source of truth: the **approved UI/UX reference** [`docs/design/pravago-ui-reference-v1.png`](design/pravago-ui-reference-v1.png) (approved by the Product Owner on 2026-12-11). For visual questions this reference has priority over any other text, including the master prompt. **No change to the design concept without Product Owner approval** (see §10).

Implementation target: Flutter **Material 3** `ThemeData` built from the tokens below (Phase 1), in `mobile/lib/app/theme/`. Tokens are defined once (Dart `ThemeExtension` + JSON export for web admin) and never hard-coded in widgets.

## 1. Brand concept (preserve)

- **Blue-violet gradients** on hero areas, primary buttons, onboarding and the app icon.
- **Green accents** for success, progress and correct answers.
- **Modern 3D car illustrations** (onboarding, empty states, marketing) on light, airy backgrounds with Uzbek landmarks as subtle scenery.
- **Rounded cards** with soft shadows on a near-white background.
- **Interactive intersections** rendered as clean top-down 3D-style road scenes.
- **Exam-readiness indicator** as a prominent percentage + progress bar / ring.
- **Premium feel:** generous whitespace, crown/gold accents for Premium, minimal clutter.
- **Uzbek navigation** labels by default (uz-Latn), fully localized to uz-Cyrl and ru.

## 2. Colour tokens

### 2.1 Brand and semantic palette (from the reference's "Ranglar" panel)

| Token | Uzbek label | Hex | Use |
|---|---|---|---|
| `primary` | Asosiy | `#4F46E5` | Primary buttons, active nav item, links, selected states |
| `secondary` | Ikkinchi | `#10B981` | Correct answer, success, progress bars, readiness ring, toggles |
| `accent` | Aktsent | `#F59E0B` | Streak flame, trophies, Premium crown, highlights |
| `error` | Xato | `#EF4444` | Wrong answer, destructive actions, "Xato javob" counts |
| `warning` | Ogohlantirish | `#FBBF24` | Warnings, timers running low |
| `info` | Axborot | `#0EA5E9` | Informational badges, tips |
| `background` | Fon | `#F8FAFC` | Light app background |
| `backgroundDark` | Qorong'i fon | `#0F172A` | Dark app background |

> ✅ **D-DS-1 (PO, 2026-12-11):** Accent = `#F59E0B`, Warning = `#FBBF24`, as in the reference. (The project settings' "Warning #F59E0B" is superseded for visual purposes.)

### 2.2 Neutrals (derived; Tailwind "slate" scale, consistent with `#F8FAFC` / `#0F172A`)
`slate50 #F8FAFC`, `slate100 #F1F5F9`, `slate200 #E2E8F0` (borders/dividers), `slate400 #94A3B8` (disabled, dark-mode secondary text), `slate500 #64748B` (secondary text on light), `slate700 #334155`, `slate900 #0F172A` (primary text on light), `surface #FFFFFF` (cards), `surfaceDark #1E293B` (cards in dark mode).

### 2.3 Accessibility "on-colour" variants (additive, does not change the concept)
Measured WCAG contrast ratios (computed with the WCAG 2.x formula on 2026-12-11):

| Pair | Ratio | Verdict |
|---|---|---|
| White text on `#4F46E5` | 6.29 : 1 | ✅ AA (all text) |
| `#4F46E5` text on `#F8FAFC` | 6.01 : 1 | ✅ AA |
| White text on `#10B981` | 2.54 : 1 | ❌ fails AA for text |
| `#0F172A` text on `#10B981` | 7.04 : 1 | ✅ AA |
| `#EF4444` text on white | 3.76 : 1 | ⚠️ large text / icons only |
| `#F59E0B` text on white | 2.15 : 1 | ❌ icons/decoration only |
| `#0EA5E9` text on white | 2.77 : 1 | ❌ icons/decoration only |

Therefore the brand colours stay exactly as approved for fills, icons, rings and bars, and **text-only variants** are used where small text sits on white: `successText #047857` (5.48:1), `errorText #DC2626` (4.83:1), `accentText #B45309` (5.02:1), `infoText #0369A1` (5.93:1). Green filled buttons with white text are avoided (none appear in the reference); if needed they use `#0F172A` text. ✅ **Approved by PO (D-DS-2, 2026-12-11).**

### 2.4 Gradients (estimated from the reference — to be confirmed through golden screenshots in Phase 1, D-DS-7)

| Token | Stops | Angle | Use |
|---|---|---|---|
| `gradientBrand` | `#4F46E5 → #7C3AED` | 135° | App icon, Premium hero, primary CTA (optional subtle) |
| `gradientHero` | `#6366F1 → #4F46E5 → #312E81` | 160° | Dark hero panels (brand panel, home header in dark mode) |
| `gradientSuccess` | `#34D399 → #10B981` | 90° | Readiness bar, progress ring |
| `gradientPremium` | `#FBBF24 → #F59E0B` | 135° | Crown, Premium badge |

### 2.5 Dark theme
Background `#0F172A`, surfaces `#1E293B`, primary tint `#818CF8` for text/icons on dark (5.98:1), success `#34D399` (9.29:1), error `#F87171` (6.45:1), secondary text `#94A3B8` (6.96:1). Dark home header uses `gradientHero` exactly as shown in the reference (S4).

## 3. Typography

From the reference: **Inter** (fallback Roboto). Inter supports Latin and Cyrillic (incl. Uzbek characters `Oʻ oʻ Gʻ gʻ Ў ў Қ қ Ғ ғ Ҳ ҳ`) — to be verified with a glyph test in Phase 1. Font files are bundled (OFL licence), subset to Latin + Cyrillic to save size; no runtime Google Fonts download.

| Token | Size / line-height | Weight | Material 3 role |
|---|---|---|---|
| `h1` | 28 / 36 | SemiBold 600 | headlineMedium |
| `h2` | 22 / 28 | SemiBold 600 | titleLarge |
| `h3` | 18 / 24 | Medium 500 | titleMedium |
| `body` | 16 / 24 | Regular 400 | bodyLarge |
| `caption` | 14 / 20 | Regular 400 | bodyMedium |
| `label` | 12 / 16 | Medium 500 | labelSmall (bottom nav, chips) |
| `display` (numbers, e.g. "72%") | 32–40 / 1.1 | Bold 700 | displaySmall, tabular figures |

All text scales with the system font size up to 200 %; layouts must not clip at 130 % (CI golden tests at 1.0 / 1.3 / 2.0). Exceptions (`PgTextScale`): the bottom bar, the text inside the readiness ring, the exam timer, counters and bottom buttons, and two large titles stop growing earlier, because full size does not fit 320 dp.

Uzbek Latin apostrophes: use `ʻ` (U+02BB) for oʻ/gʻ and `ʼ` (U+02BC) for the tutuq belgisi in content; UI strings follow the same rule (checked in i18n lint).

## 4. Spacing, radius, elevation (measured from the reference, ±2 px)

- **Spacing scale (4-pt grid):** 4, 8, 12, 16, 20, 24, 32, 40. Screen side padding 16; card inner padding 16; gap between cards 12.
- **Radius:** `radiusSm 8` (chips, small badges), `radiusMd 12` (option tiles, inputs, buttons), `radiusLg 16` (cards, home tiles), `radiusXl 24` (bottom sheets, phone-level containers), `radiusFull` (pills, avatar, FAB-like "next" button).
- **Elevation:** soft, low-contrast shadows only: `shadowCard = 0 4 16 rgba(15,23,42,0.06)`, `shadowRaised = 0 8 24 rgba(79,70,229,0.18)` for primary CTAs. On low-end devices (Reduced effects mode) shadows fall back to 1 px `slate200` borders.

## 5. Components (as in the reference)

| Component | Spec |
|---|---|
| **Primary button** ("Asosiy tugma") | Filled `primary`, white label 16/600, height 52, radius 12, full-width at bottom of screen; trailing `→` icon on forward actions ("Boshlash →", "Keyingi →"). |
| **Secondary button** ("Ikkinchi tugma") | White surface, 1 px `slate200` border, `slate900` label, same size. |
| **Icon button (back/bookmark)** | 48×48 touch target, outlined rounded square. |
| **Answer option tile** | White, 1 px `slate200`, radius 12, leading radio; selected-correct: `secondary` border 2 px + 10 % green fill + check icon; selected-wrong: `error` border + 8 % red fill + cross icon. Never rely on colour alone (icons + screen-reader text). |
| **Selection card** (category choice) | Leading coloured icon, title 16/600 + caption, trailing check in `secondary` when selected. |
| **Home tile** | 2×2 grid, white card radius 16, coloured rounded-square icon (primary/violet/amber/purple), title 16/600 + caption. Tiles: Testlar · **Biletlar** (caption without "Rasmiy", D-DS-4) · Imtihon · AI instruktor. A tile whose feature is not implemented yet uses the **disabled state**: 60 % opacity, "Tez kunda" badge, not tappable to a fake screen (D-DS-6). |
| **Readiness card** | Title "Imtihonga tayyorgarlik", large percentage (display), trophy illustration, `gradientSuccess` bar. Helper text is a **labelled learning estimate** (D-DS-3), e.g. uz-Latn "Taxminiy baho · yana 4–6 kun mashq qilish tavsiya etiladi" with caption "Bu oʻquv bahosi, imtihondan oʻtish kafolati emas". Never "siz tayyorsiz" or any guarantee. |
| **Progress ring** | 8–10 px stroke `secondary` on `slate200` track, centred % label. |
| **Daily task card** ("Bugungi vazifa") | Icon + title + caption ("12 ta savol") + round green play button. |
| **Chips / tabs** | Pill chips; selected = `primary` fill + white label; segmented tabs on Results screen. |
| **Search field** | Rounded 12, leading search icon, `slate100` fill. |
| **Sign list item** | Sign artwork 48 px, sign number (bold) + localized name. |
| **AI chat bubbles** | User bubble `primary` fill, white text, right-aligned; AI bubble white card with bot avatar, sections "Javob", "Tushuntirish", "Asos" (rule reference), optional embedded sign card. |
| **Plan selector (paywall)** | Radio rows with price and discount badge (`error` pill "-32 %"), selected row `secondary` border; CTA with crown icon. |
| **Profile header** | Avatar with Premium badge, three stats (daraja / XP / yutuq), list menu with leading coloured icons and chevrons. |
| **Bottom navigation** | 4 items: **Bosh sahifa · Oʻqish · Statistika · Profil**; active = `primary` icon + label; height 64 + safe-area. |
| **Toggle / checkbox / radio** | Material 3, coloured `secondary` (toggle on) and `primary` (radio/checkbox). |

## 6. Iconography and illustration

- Icons: rounded, filled-tonal style as in the reference ("Ilova ikonkalari"); one consistent set (Material Symbols Rounded, Apache 2.0) plus custom icons where needed.
- **Feature icon tiles** use rounded squares with brand fills: play (primary), book (secondary), graduation cap (info), robot (violet), trophy (accent), crown (premium gradient).
- **3D car illustrations and scenes must be original or properly licensed (D-DS-5).** Phase 1 uses simple original placeholder illustrations (clearly marked as placeholders) until commissioned art arrives. The reference vehicles are style guidance; final artwork must not reproduce identifiable manufacturer designs, logos or badges, and needs a licence record in `content_media_asset` (see CONTENT_POLICY).
- Traffic signs are drawn as clean vector artwork following the official sign shapes and colours (sign shapes themselves are regulatory and public; artwork is ours).
- Illustrations ship as WebP (2 densities) with lazy loading; Lottie/Rive only for short, optional animations, disabled in Reduced effects mode.

## 7. Motion

- Durations: 150 ms (micro), 250 ms (component), 350 ms (screen). Curves: Material 3 emphasized / standard.
- Correct answer: brief green pulse + check; wrong answer: short horizontal shake (respecting "reduce motion").
- Progress ring/bar animate on first appearance only.
- Reduced effects mode (auto on < 3 GB RAM or system reduce-motion): no blur, no parallax, cross-fades only.

## 8. Layout and responsiveness

- Designed for 360–430 dp width phones; tablets use a 2-column layout with max content width 640 dp.
- Minimum touch target 48 × 48 dp.
- Safe areas respected; bottom CTA pinned above the system navigation bar.

## 9. Localization and content in UI

- Default locale uz-Latn; uz-Cyrl and ru selectable. Strings in ARB files; no concatenated sentences; ICU plurals ("12 ta savol" / "12 вопросов").
- Labels taken from the reference become the uz-Latn source strings (e.g. "Bosh sahifa", "Oʻqish", "Statistika", "Profil", "Davom etish", "Testni boshlash", "Keyingi", "Tekshirish", "Premium'ga oʻtish").
- Mock values in the reference (names, 72 %, 1 240 questions, prices) are illustrative and are not product data.
- Copy that differs from the reference only because of D-DS-3/D-DS-4 (readiness wording, "Biletlar" caption) is an approved text change, not a layout change.

## 10. Design decisions (recorded 2026-12-11)

Preserved without change: the approved reference image, Inter typography, four-tab bottom navigation, blue-violet gradients, green accents.

| ID | Decision (PO) | Applied in |
|---|---|---|
| D-DS-1 | ✅ Accent `#F59E0B`; Warning `#FBBF24`. | §2.1 |
| D-DS-2 | ✅ Accessible darker **text-only** colour variants approved. | §2.3 |
| D-DS-3 | ✅ No guaranteed-readiness wording; readiness is a clearly labelled learning estimate. | §5 Readiness card, §9 |
| D-DS-4 | ✅ "Biletlar" instead of "Rasmiy biletlar" until official status is verified. | §5 Home tile |
| D-DS-5 | ✅ Original or properly licensed 3D vehicle illustrations only. | §6 |
| D-DS-6 | ✅ Interactive intersections must ship before the commercial launch; non-functional features are never shown as available. | §5 Home tile (disabled "Tez kunda" state), PRD §4 |
| D-DS-7 | ✅ Gradients and component radii to be confirmed via golden screenshots (Phase 1). | §2.4, §4 |

Any further change to the design concept requires a new entry here and PO approval before implementation.
