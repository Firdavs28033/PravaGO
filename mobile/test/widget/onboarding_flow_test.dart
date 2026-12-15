import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pravago/features/settings/domain/app_settings.dart';

import '../helpers/pump_app.dart';

void main() {
  testWidgets(
    'first run: splash → language → onboarding → category → starting test → home',
    (tester) async {
      setScreen(tester);
      final repo = await pumpApp(tester, settings: const AppSettings());
      expect(find.text('PravaGO', findRichText: true), findsWidgets);

      await passSplash(tester);
      expect(find.text('Tilni tanlang'), findsOneWidget);

      // Switching language applies immediately and is persisted.
      await tester.tap(find.byKey(const ValueKey('lang-ru')));
      await tester.pumpAndSettle();
      expect(find.text('Выберите язык'), findsOneWidget);
      expect(repo.saved?.language, AppLanguage.russian);

      await tester.tap(find.byKey(const ValueKey('lang-uz')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('language-continue')));
      await tester.pumpAndSettle();

      expect(find.text('Haydovchilik sari birinchi qadam!'), findsOneWidget);
      for (var i = 0; i < 3; i++) {
        await tester.tap(find.byKey(const ValueKey('onboarding-next')));
        await tester.pumpAndSettle();
      }

      expect(find.text('Toifani tanlang'), findsOneWidget);
      // Continue is disabled until a category is chosen.
      await tester.tap(find.byKey(const ValueKey('category-continue')));
      await tester.pumpAndSettle();
      expect(find.text('Toifani tanlang'), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('category-B')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('category-continue')));
      await tester.pumpAndSettle();

      // Starting test offer (design reference), skippable.
      expect(find.text('Boshlangʻich test'), findsOneWidget);
      expect(find.text('10 ta savol'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('placement-later')));
      await tester.pumpAndSettle();

      expect(find.text('Xush kelibsiz!'), findsOneWidget);
      expect(repo.saved?.onboardingDone, isTrue);
      expect(repo.saved?.category, LicenceCategory.b);
    },
  );

  testWidgets('returning user goes from splash straight to home', (
    tester,
  ) async {
    setScreen(tester);
    await pumpApp(tester);
    await passSplash(tester);
    expect(find.text('Xush kelibsiz!'), findsOneWidget);
  });
}
