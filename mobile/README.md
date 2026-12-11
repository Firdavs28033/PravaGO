# PravaGO mobile (Flutter)

Flutter 3.50.3 (stable) / Dart 3.14.3. Android first; iOS later.

## Flavours

| Flavour | Application ID | Entrypoint | Backend |
|---|---|---|---|
| dev | `uz.pravago.app.dev` | `lib/main_dev.dart` | local, `http://10.0.2.2:8000/api/v1/` (emulator) |
| staging | `uz.pravago.app.staging` | `lib/main_staging.dart` | HTTPS only (no server yet) |
| prod | `uz.pravago.app` | `lib/main_prod.dart` | HTTPS only (no server yet) |

Only `dev` shows the DEV banner and the component gallery with `[SYNTHETIC]` data.

## Commands

```bash
flutter pub get
dart run build_runner build --delete-conflicting-outputs   # Drift code
flutter gen-l10n                                           # ARB -> lib/l10n/gen
flutter analyze
flutter test                                               # unit + widget + golden
flutter test --update-goldens --tags golden                # after an APPROVED visual change
flutter run --flavor dev -t lib/main_dev.dart
flutter build apk --debug --flavor dev -t lib/main_dev.dart
```

Generated files (`*.g.dart`, `lib/l10n/gen/`) are committed.

## Layout

```
lib/
  app/        config (flavours), router, theme (tokens from docs/DESIGN_SYSTEM.md)
  core/       db (Drift), network (Dio), storage (secure), widgets, illustrations
  features/   <feature>/{domain,data,presentation}
  l10n/       app_uz.arb (template), app_uz_Cyrl.arb, app_ru.arb
test/
  unit/ widget/ golden/ (goldens/*.png are the reference screenshots)
tool/generate_icons.py   original launcher icon generator
```
