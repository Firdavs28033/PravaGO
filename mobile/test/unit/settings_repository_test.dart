import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pravago/core/db/app_database.dart';
import 'package:pravago/features/settings/data/settings_repository.dart';
import 'package:pravago/features/settings/domain/app_settings.dart';

void main() {
  late AppDatabase db;
  late SettingsRepository repo;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    repo = SettingsRepository(db);
  });
  tearDown(() => db.close());

  test('defaults: Uzbek Latin, system theme, onboarding not done', () async {
    final s = await repo.load();
    expect(s, const AppSettings());
    expect(s.language, AppLanguage.uzLatin);
    expect(s.themeMode, ThemeModeSetting.system);
    expect(s.onboardingDone, isFalse);
    expect(s.category, isNull);
  });

  test('round-trips every field through SQLite', () async {
    const s = AppSettings(
      language: AppLanguage.uzCyrillic,
      themeMode: ThemeModeSetting.dark,
      reducedMotion: true,
      haptics: false,
      onboardingDone: true,
      category: LicenceCategory.a1,
    );
    await repo.save(s);
    expect(await repo.load(), s);
  });

  test('unknown stored values fall back to safe defaults', () async {
    await db.writeValue('settings.language', 'xx');
    await db.writeValue('settings.theme', 'neon');
    await db.writeValue('settings.category', 'C');
    final s = await repo.load();
    expect(s.language, AppLanguage.uzLatin);
    expect(s.themeMode, ThemeModeSetting.system);
    expect(s.category, isNull);
  });
}
