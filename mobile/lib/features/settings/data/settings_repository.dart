import '../../../core/db/app_database.dart';
import '../domain/app_settings.dart';

/// Persists [AppSettings] in the local Drift key-value table.
class SettingsRepository {
  SettingsRepository(this._db);

  final AppDatabase _db;

  static const _kLanguage = 'settings.language';
  static const _kTheme = 'settings.theme';
  static const _kReducedMotion = 'settings.reduced_motion';
  static const _kHaptics = 'settings.haptics';
  static const _kOnboarding = 'settings.onboarding_done';
  static const _kCategory = 'settings.category';

  Future<AppSettings> load() async {
    final m = await _db.readAll();
    return AppSettings(
      language: AppLanguage.fromCode(m[_kLanguage]),
      themeMode: ThemeModeSetting.fromName(m[_kTheme]),
      reducedMotion: m[_kReducedMotion] == 'true',
      haptics: m[_kHaptics] != 'false', // on unless switched off
      onboardingDone: m[_kOnboarding] == 'true',
      category: LicenceCategory.fromCode(m[_kCategory]),
    );
  }

  Future<void> save(AppSettings s) async {
    await _db.transaction(() async {
      await _db.writeValue(_kLanguage, s.language.code);
      await _db.writeValue(_kTheme, s.themeMode.name);
      await _db.writeValue(_kReducedMotion, '${s.reducedMotion}');
      await _db.writeValue(_kHaptics, '${s.haptics}');
      await _db.writeValue(_kOnboarding, '${s.onboardingDone}');
      if (s.category != null) {
        await _db.writeValue(_kCategory, s.category!.code);
      }
    });
  }
}
