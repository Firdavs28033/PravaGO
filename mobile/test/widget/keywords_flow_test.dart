import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pravago/app/config/app_config.dart';
import 'package:pravago/app/router/app_router.dart';
import 'package:pravago/app/router/routes.dart';
import 'package:pravago/features/keywords/data/keywords_repository.dart';
import 'package:pravago/features/settings/domain/app_settings.dart';

import '../helpers/pump_app.dart';

Future<void> _tap(WidgetTester tester, String key) async {
  await tester.tap(find.byKey(ValueKey(key)));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('learn hub opens the keywords; a topic filters them', (
    tester,
  ) async {
    setScreen(tester);
    await pumpApp(tester, location: Routes.learn);
    await tester.scrollUntilVisible(
      find.text('Kalit soʻzlar'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await Scrollable.ensureVisible(
      tester.element(find.text('Kalit soʻzlar')),
      alignment: 0.5,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Kalit soʻzlar'));
    await tester.pumpAndSettle();

    expect(find.text('70 · 60 · 30 · 20'), findsOneWidget);
    expect(find.text('YHQ, 78-band'), findsOneWidget);
    expect(find.textContaining('Instruktor hali tekshirmagan'), findsOneWidget);

    await _tap(tester, 'keyword-group-distance');
    expect(find.text('70 · 60 · 30 · 20'), findsNothing);
    expect(find.text('15 va 30 m'), findsOneWidget);
  });

  testWidgets('memorising: reveal, forget, remember, done; progress is kept', (
    tester,
  ) async {
    setScreen(tester);
    final known = MemoryKnownKeywordsRepository();
    await pumpApp(tester, location: Routes.keywords, keywords: known);
    await _tap(tester, 'keyword-group-speed');
    expect(find.text('6 tadan 0 tasi yodlandi'), findsOneWidget);
    await _tap(tester, 'keywords-start');

    // The key is hidden until the learner asks for it.
    expect(find.text('Aholi punktidagi eng yuqori tezliklar'), findsOneWidget);
    expect(find.text('70 · 60 · 30 · 20'), findsNothing);
    await _tap(tester, 'keyword-reveal');
    expect(find.text('70 · 60 · 30 · 20'), findsOneWidget);
    await _tap(tester, 'keyword-again');
    expect(known.ids, isEmpty);

    for (var i = 0; i < 6; i++) {
      await _tap(tester, 'keyword-reveal');
      await _tap(tester, 'keyword-remembered');
    }
    expect(find.text('Barakalla!'), findsOneWidget);
    expect(known.ids, hasLength(6));

    await tester.tap(find.text('Yopish'));
    await tester.pumpAndSettle();
    expect(find.text('6 tadan 6 tasi yodlandi'), findsOneWidget);
    expect(find.text('Hammasini takrorlash'), findsOneWidget);
  });

  testWidgets('a card forgotten later is no longer counted as memorised', (
    tester,
  ) async {
    setScreen(tester);
    final known = MemoryKnownKeywordsRepository()
      ..ids = {
        'speed-settlement',
        'speed-highway',
        'speed-special',
        'speed-school',
        'speed-slow-right',
        'speed-motorway',
      };
    await pumpApp(
      tester,
      location: Routes.keywordDrill('speed'),
      keywords: known,
    );
    await _tap(tester, 'keyword-reveal');
    await _tap(tester, 'keyword-again');
    expect(known.ids, isNot(contains('speed-settlement')));
    expect(known.ids, hasLength(5));
  });

  testWidgets('production hides cards without an instructor review', (
    tester,
  ) async {
    setScreen(tester, size: const Size(412, 3000));
    await pumpApp(tester, config: AppConfig.prod(), location: Routes.learn);
    expect(find.text('Yoʻl belgilari'), findsOneWidget);
    expect(find.text('Kalit soʻzlar'), findsNothing);
  });

  for (final lang in AppLanguage.values) {
    testWidgets('no overflow on a small phone with large text: ${lang.code}', (
      tester,
    ) async {
      setScreen(tester, size: const Size(320, 568), textScale: 1.5);
      await pumpApp(
        tester,
        settings: AppSettings(
          onboardingDone: true,
          category: LicenceCategory.b,
          language: lang,
        ),
        location: Routes.keywords,
      );
      for (var i = 0; i < 40; i++) {
        await tester.drag(find.byType(CustomScrollView), const Offset(0, -450));
        await tester.pump();
      }
      expect(tester.takeException(), isNull);

      containerOf(tester)
          .read(routerProvider)
          .go(Routes.keywordDrill('manoeuvres'));
      await tester.pumpAndSettle();
      await _tap(tester, 'keyword-reveal');
      expect(tester.takeException(), isNull);
    });
  }
}
