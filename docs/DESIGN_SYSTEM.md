# PravaGO — Design System

Status: **Draft — Phase 0.** Version 0.2.0 (2026-12-11).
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

> ⚠️ **Conflict to resolve (D-DS-1):** the project settings list *Warning `#F59E0B`*, while the approved reference shows *Accent `#F59E0B`* and *Warning `#FBBF24`*. Per the PO's rule that the reference wins on visual questions, this document follows the reference. PO to confirm.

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

Therefore the brand colours stay exactly as approved for fills, icons, rings and bars, and **text-only variants** are used where small text sits on white: `successText #047857` (5.48:1), `errorText #DC2626` (4.83:1), `accentText #B45309` (5.02:1), `infoText #0369A1` (5.93:1). Green filled buttons with white text are avoided (none appear in the reference); if needed they use `#0F172A` text. **PO approval requested (D-DS-2).**

### 2.4 Gradients (estimated from the reference — to be confirmed in Phase 1)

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

All text scales with the system font size up to 200 %; layouts must not clip at 130 % (CI golden tests at 1.0 / 1.3 / 2.0).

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
| **Home tile** | 2×2 grid, white card radius 16, coloured rounded-square icon (primary/violet/amber/purple), title 16/600 + caption. |
| **Readiness card** | Title "Imtihonga tayyorgarlik", large percentage (display), trophy illustration, `gradientSuccess` bar, helper text. **Helper text must be an estimate label (see D-DS-3).** |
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
- **3D car illustrations and scenes must be original or properly licensed.** The reference vehicles are style guidance; final artwork must not reproduce identifiable manufacturer designs, logos or badges, and needs a licence record in `content_media_asset` (see CONTENT_POLICY).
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

## 10. Design decisions requiring Product Owner approval

These are **questions, not changes**. Nothing here is implemented until approved.

| ID | Topic | Observation in reference | Proposal |
|---|---|---|---|
| D-DS-1 | Warning colour | Settings: Warning `#F59E0B`; reference: Accent `#F59E0B`, Warning `#FBBF24`. | Follow the reference (current doc). |
| D-DS-2 | Text contrast | Green/red/amber/sky text on white fails WCAG AA. | Keep approved colours for fills/icons; add darker text-only variants (§2.3). |
| D-DS-3 | Readiness wording | Home shows "Yana 4–6 kun, siz tayyorsiz!" — reads as a promise. Requirements say readiness must be labelled as an estimate. | Keep layout; wording e.g. "Taxminiy baho: yana 4–6 kun mashq qiling" + small "Bu oʻquv bahosi, imtihon kafolati emas". |
| D-DS-4 | "Rasmiy biletlar" label | Tile caption says "Official tickets". | Use "Biletlar" with a neutral caption until licensed official content exists (CONTENT_POLICY). |
| D-DS-5 | Car artwork | Reference cars resemble real production models. | Commission original 3D vehicles in the same style. |
| D-DS-6 | Interactive intersections | Shown as core design; scheduled for Phase 7 (post-MVP). | Keep design; home tile can show "Tez kunda" until Phase 7, or move scenarios into MVP (cost/time impact). |
| D-DS-7 | Gradient stops / exact radii | Not specified numerically in the reference. | Use §2.4/§4 values; confirm with screenshots in Phase 1. |
