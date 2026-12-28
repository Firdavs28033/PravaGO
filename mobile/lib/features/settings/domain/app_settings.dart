import 'package:flutter/widgets.dart';

/// UI languages supported by PravaGO. Uzbek Latin is the default.
enum AppLanguage {
  uzLatin('uz', Locale('uz')),
  uzCyrillic(
    'uz_Cyrl',
    Locale.fromSubtags(languageCode: 'uz', scriptCode: 'Cyrl'),
  ),
  russian('ru', Locale('ru'));

  const AppLanguage(this.code, this.locale);

  /// Stable storage code.
  final String code;
  final Locale locale;

  static AppLanguage fromCode(String? code) => AppLanguage.values.firstWhere(
    (l) => l.code == code,
    orElse: () => AppLanguage.uzLatin,
  );
}

/// Licence categories with an approved, versioned exam config (D-03).
/// Others are added only after their parameters are approved.
enum LicenceCategory {
  b('B'),
  a1('A1');

  const LicenceCategory(this.code);
  final String code;

  static LicenceCategory? fromCode(String? code) {
    for (final c in LicenceCategory.values) {
      if (c.code == code) return c;
    }
    return null;
  }
}

/// Local, device-only preferences.
@immutable
class AppSettings {
  const AppSettings({
    this.language = AppLanguage.uzLatin,
    this.themeMode = ThemeModeSetting.system,
    this.reducedMotion = false,
    this.haptics = true,
    this.onboardingDone = false,
    this.category,
  });

  final AppLanguage language;
  final ThemeModeSetting themeMode;
  final bool reducedMotion;

  /// Light vibration after a correct answer in practice.
  final bool haptics;
  final bool onboardingDone;
  final LicenceCategory? category;

  AppSettings copyWith({
    AppLanguage? language,
    ThemeModeSetting? themeMode,
    bool? reducedMotion,
    bool? haptics,
    bool? onboardingDone,
    LicenceCategory? category,
  }) => AppSettings(
    language: language ?? this.language,
    themeMode: themeMode ?? this.themeMode,
    reducedMotion: reducedMotion ?? this.reducedMotion,
    haptics: haptics ?? this.haptics,
    onboardingDone: onboardingDone ?? this.onboardingDone,
    category: category ?? this.category,
  );

  @override
  bool operator ==(Object other) =>
      other is AppSettings &&
      other.language == language &&
      other.themeMode == themeMode &&
      other.reducedMotion == reducedMotion &&
      other.haptics == haptics &&
      other.onboardingDone == onboardingDone &&
      other.category == category;

  @override
  int get hashCode => Object.hash(
    language,
    themeMode,
    reducedMotion,
    haptics,
    onboardingDone,
    category,
  );
}

/// Mirrors Material's ThemeMode without depending on the Material package in
/// the domain layer.
enum ThemeModeSetting {
  system,
  light,
  dark;

  static ThemeModeSetting fromName(String? name) => ThemeModeSetting.values
      .firstWhere((m) => m.name == name, orElse: () => ThemeModeSetting.system);
}
