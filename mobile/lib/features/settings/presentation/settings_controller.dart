import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../data/settings_repository.dart';
import '../domain/app_settings.dart';

final settingsRepositoryProvider = Provider<SettingsRepository>(
  (ref) => SettingsRepository(ref.watch(databaseProvider)),
);

/// Settings loaded before `runApp`, so the first frame already has the right
/// language and theme. Overridden in `bootstrap()` and in tests.
final initialSettingsProvider = Provider<AppSettings>(
  (ref) => const AppSettings(),
);

final settingsControllerProvider =
    NotifierProvider<SettingsController, AppSettings>(SettingsController.new);

class SettingsController extends Notifier<AppSettings> {
  @override
  AppSettings build() => ref.read(initialSettingsProvider);

  Future<void> _update(AppSettings next) async {
    state = next;
    await ref.read(settingsRepositoryProvider).save(next);
  }

  Future<void> setLanguage(AppLanguage l) =>
      _update(state.copyWith(language: l));
  Future<void> setThemeMode(ThemeModeSetting m) =>
      _update(state.copyWith(themeMode: m));
  Future<void> setReducedMotion({required bool value}) =>
      _update(state.copyWith(reducedMotion: value));
  Future<void> setHaptics({required bool value}) =>
      _update(state.copyWith(haptics: value));
  Future<void> setCategory(LicenceCategory c) =>
      _update(state.copyWith(category: c));
  Future<void> completeOnboarding() =>
      _update(state.copyWith(onboardingDone: true));
}
