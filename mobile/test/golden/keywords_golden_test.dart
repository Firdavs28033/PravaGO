@Tags(['golden'])
library;

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pravago/app/router/routes.dart';
import 'package:pravago/features/keywords/data/keywords_repository.dart';
import 'package:pravago/features/settings/domain/app_settings.dart';

import '../helpers/pump_app.dart';

void main() {
  Future<void> golden(
    WidgetTester tester,
    String name,
    String location, {
    ThemeModeSetting theme = ThemeModeSetting.light,
    AppLanguage language = AppLanguage.uzLatin,
    bool reveal = false,
  }) async {
    setScreen(tester);
    await pumpApp(
      tester,
      settings: AppSettings(
        onboardingDone: true,
        category: LicenceCategory.b,
        themeMode: theme,
        language: language,
      ),
      keywords: MemoryKnownKeywordsRepository()..ids = {'speed-settlement'},
      location: location,
    );
    if (reveal) {
      await tester.tap(find.byKey(const ValueKey('keyword-reveal')));
      await tester.pumpAndSettle();
    }
    await expectLater(
      find.byType(PravaGoAppFinder.type),
      matchesGoldenFile('goldens/$name.png'),
    );
  }

  testWidgets(
    'keywords light',
    (t) => golden(t, 'keywords_light', Routes.keywords),
  );
  testWidgets(
    'keywords dark ru',
    (t) => golden(
      t,
      'keywords_dark_ru',
      Routes.keywords,
      theme: ThemeModeSetting.dark,
      language: AppLanguage.russian,
    ),
  );
  testWidgets(
    'keyword question light',
    (t) => golden(t, 'keyword_question_light', Routes.keywordDrill('stopping')),
  );
  testWidgets(
    'keyword answer light',
    (t) => golden(
      t,
      'keyword_answer_light',
      Routes.keywordDrill('stopping'),
      reveal: true,
    ),
  );
}
