import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pravago/app/router/routes.dart';
import 'package:pravago/features/settings/domain/app_settings.dart';

import '../helpers/pump_app.dart';

Future<void> _choose(WidgetTester tester, String tile, Object option) async {
  await tester.tap(find.byKey(ValueKey(tile)));
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(ValueKey('option-$option')));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('runtime language switch: uz Latin → uz Cyrillic → Russian', (
    tester,
  ) async {
    setScreen(tester);
    final repo = await pumpApp(tester, location: Routes.profile);
    expect(find.text('Profil'), findsWidgets);

    await _choose(tester, 'settings-language', AppLanguage.uzCyrillic);
    expect(find.text('Профил'), findsWidgets);
    expect(find.text('Бош саҳифа'), findsOneWidget);
    expect(repo.saved?.language, AppLanguage.uzCyrillic);

    await _choose(tester, 'settings-language', AppLanguage.russian);
    expect(find.text('Профиль'), findsWidgets);
    expect(find.text('Главная'), findsOneWidget);
    expect(repo.saved?.language, AppLanguage.russian);
  });

  testWidgets('theme switch: light → dark → system', (tester) async {
    setScreen(tester);
    final repo = await pumpApp(
      tester,
      settings: const AppSettings(
        onboardingDone: true,
        themeMode: ThemeModeSetting.light,
      ),
      location: Routes.profile,
    );
    Brightness brightness() =>
        Theme.of(tester.element(find.text('Mehmon'))).brightness;
    expect(brightness(), Brightness.light);

    await _choose(tester, 'settings-theme', ThemeModeSetting.dark);
    expect(brightness(), Brightness.dark);
    expect(repo.saved?.themeMode, ThemeModeSetting.dark);

    await _choose(tester, 'settings-theme', ThemeModeSetting.system);
    expect(repo.saved?.themeMode, ThemeModeSetting.system);
  });

  testWidgets('reduced motion toggle persists', (tester) async {
    setScreen(tester);
    final repo = await pumpApp(tester, location: Routes.profile);
    final toggle = find.byKey(const ValueKey('settings-reduced-motion'));
    await tester.scrollUntilVisible(toggle, 200);
    await tester.tap(toggle);
    await tester.pumpAndSettle();
    expect(repo.saved?.reducedMotion, isTrue);
  });
}
