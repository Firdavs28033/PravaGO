import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pravago/app/router/routes.dart';
import 'package:pravago/core/widgets/answer_option.dart';
import 'package:pravago/core/widgets/motion.dart';
import 'package:pravago/features/settings/domain/app_settings.dart';

import '../helpers/duel_app.dart';
import '../helpers/pump_app.dart';

Finder key(String k) => find.byKey(ValueKey(k));
String textOf(WidgetTester t, String k) => t.widget<Text>(key(k)).data!;

/// Leaves the duel screen so that its timers stop.
Future<void> close(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox());
  await tester.pump(const Duration(seconds: 3));
}

Future<void> poll(WidgetTester tester) async {
  await tester.pump(const Duration(milliseconds: 1500));
  await settleDuel(tester);
}

Future<void> tap(WidgetTester tester, Finder f) async {
  await tester.ensureVisible(f);
  await tester.pump();
  await tester.tap(f);
  await settleDuel(tester);
}

void main() {
  testWidgets('guest is asked to sign in', (tester) async {
    setScreen(tester);
    await pumpApp(tester, location: Routes.duels);
    expect(find.text('Duel uchun hisob kerak'), findsOneWidget);
    await tester.tap(key('duel-sign-in'));
    await tester.pumpAndSettle();
    expect(find.text('Hisobga kirish'), findsWidgets);
  });

  testWidgets('profile opens the lobby; the nickname can be changed', (
    tester,
  ) async {
    setScreen(tester);
    final (_, arena) = await pumpDuelApp(tester, location: Routes.profile);
    await tap(tester, key('profile-duels'));
    expect(textOf(tester, 'duel-rating'), '1000');
    expect(textOf(tester, 'duel-nickname'), arena.nickname);
    await tap(tester, key('duel-change-nickname'));
    expect(textOf(tester, 'duel-nickname'), 'Oqil Tulpor 9090');
    await close(tester);
  });

  testWidgets('live duel from the search to the rating change', (tester) async {
    setScreen(tester);
    final (_, arena) = await pumpDuelApp(tester, location: Routes.duels);
    await tap(tester, key('duel-start'));
    expect(find.text('Raqib qidirilmoqda'), findsOneWidget);
    expect(key('duel-play-now'), findsNothing);

    arena.opponentJoins();
    await poll(tester);
    expect(find.text('Ziyrak Burgut 1377'), findsOneWidget);
    expect(textOf(tester, 'duel-clock'), '04:21');

    final right = {for (final q in arena.questions) q.correct};
    for (final correct in [true, false, true]) {
      await tapAnswer(tester, right, correct: correct);
      final shown = tester.widgetList<AnswerOption>(find.byType(AnswerOption));
      expect(shown.any((o) => o.state == AnswerState.correct), isTrue);
      expect(shown.any((o) => o.state == AnswerState.wrong), !correct);
      await settleDuel(tester, const Duration(milliseconds: 150));
    }
    expect(arena.correct, 2);
    expect(find.text('Raqib hali oʻynayapti'), findsOneWidget);

    arena
      ..opponentAnswered = 3
      ..opponentCorrect = 1
      ..finish('win', after: 1020);
    await poll(tester);
    expect(textOf(tester, 'duel-outcome'), 'Gʻalaba!');
    expect(textOf(tester, 'duel-score'), '2 : 1');
    expect(textOf(tester, 'duel-rating-change'), 'Reyting: 1000 → 1020 (+20)');
    final polls = arena.calls.length;
    await tester.pump(const Duration(seconds: 10));
    expect(arena.calls.length, polls, reason: 'no polling after the end');

    await tap(tester, find.text('2'));
    expect(find.text('Izoh'), findsOneWidget); // explanation of question 2
    await close(tester);
  });

  testWidgets('a right answer vibrates, a wrong one shakes', (tester) async {
    setScreen(tester);
    var vibrations = 0;
    final messenger = tester.binding.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
      if (call.method == 'HapticFeedback.vibrate') vibrations++;
      return null;
    });
    addTearDown(
      () => messenger.setMockMethodCallHandler(SystemChannels.platform, null),
    );
    final (_, arena) = await pumpDuelApp(
      tester,
      location: Routes.duel(),
      prepare: (a) => a.opponentJoins(),
    );
    final right = {for (final q in arena.questions) q.correct};
    bool shaking() =>
        tester.widgetList<PgShake>(find.byType(PgShake)).any((s) => s.active);

    await tapAnswer(tester, right, correct: true);
    expect(vibrations, 1);
    expect(shaking(), isFalse);
    await settleDuel(tester, const Duration(milliseconds: 150));
    await tapAnswer(tester, right, correct: false);
    expect(vibrations, 1);
    expect(shaking(), isTrue);
    await settleDuel(tester, const Duration(milliseconds: 150));
    await close(tester);
  });

  testWidgets('without an opponent the learner can play alone', (tester) async {
    setScreen(tester);
    final (_, arena) = await pumpDuelApp(
      tester,
      location: Routes.duel(),
      count: 1,
      prepare: (a) => a.waitedMs = 13000,
    );
    await tap(tester, key('duel-play-now'));
    expect(arena.status, 'open');
    await tapAnswer(tester, {arena.questions.single.correct}, correct: true);
    await settleDuel(tester, const Duration(milliseconds: 150));
    expect(find.text('Javoblaringiz saqlandi'), findsOneWidget);
    expect(textOf(tester, 'duel-score'), '1 : ?');
    await close(tester);
  });

  testWidgets('a hidden score of an earlier opponent shows as unknown', (
    tester,
  ) async {
    setScreen(tester);
    final (_, _) = await pumpDuelApp(
      tester,
      location: Routes.duel(),
      prepare: (a) => a.opponentJoins(live: false),
    );
    expect(find.text('?'), findsOneWidget);
    await close(tester);
  });

  testWidgets('an answer given offline is sent when the network is back', (
    tester,
  ) async {
    setScreen(tester);
    final (server, arena) = await pumpDuelApp(
      tester,
      location: Routes.duel(),
      prepare: (a) => a.opponentJoins(),
    );
    server.offline = true;
    await tapAnswer(tester, {
      for (final q in arena.questions) q.correct,
    }, correct: true);
    await settleDuel(tester);
    expect(find.textContaining('Aloqa uzildi'), findsOneWidget);
    expect(arena.answers, isEmpty);
    server.offline = false;
    await poll(tester);
    await poll(tester);
    expect(find.textContaining('Aloqa uzildi'), findsNothing);
    expect(arena.answers, [arena.questions.first.correct]);
    await close(tester);
  });

  testWidgets('leaving a running duel is confirmed and loses it', (
    tester,
  ) async {
    setScreen(tester);
    final (_, arena) = await pumpDuelApp(
      tester,
      location: Routes.duel(),
      prepare: (a) => a.opponentJoins(),
    );
    await tap(tester, key('duel-close'));
    expect(find.text('Taslim boʻlasizmi?'), findsOneWidget);
    expect(arena.resigned, isFalse);
    await tap(tester, key('duel-leave-confirm'));
    expect(arena.resigned, isTrue);
    expect(textOf(tester, 'duel-outcome'), 'Bu safar raqib yutdi');
    await close(tester);
  });

  testWidgets('closing a search cancels it', (tester) async {
    setScreen(tester);
    final (_, arena) = await pumpDuelApp(tester, location: Routes.duels);
    await tap(tester, key('duel-start'));
    await tap(tester, key('duel-close'));
    expect(arena.calls, contains('POST duels/duel-1/resign'));
    expect(key('duel-start'), findsOneWidget);
    await close(tester);
  });

  testWidgets('a match whose response was lost is found again', (tester) async {
    setScreen(tester);
    final (_, arena) = await pumpDuelApp(tester, location: Routes.duel());
    arena
      ..id = 'duel-2'
      ..opponentJoins();
    await poll(tester);
    expect(find.byType(AnswerOption), findsWidgets);
    await close(tester);
  });

  testWidgets('problems are explained and can be retried', (tester) async {
    setScreen(tester);
    final (_, arena) = await pumpDuelApp(
      tester,
      location: Routes.duel(),
      prepare: (a) => a.searchProblem = 'content_not_supported',
    );
    expect(find.textContaining('server bilan mos emas'), findsOneWidget);
    arena.searchProblem = null;
    await tap(tester, key('duel-retry'));
    expect(find.text('Raqib qidirilmoqda'), findsOneWidget);
    await close(tester);
  });

  for (final lang in AppLanguage.values) {
    testWidgets('screens fit at 200% text on a small phone (${lang.name})', (
      tester,
    ) async {
      setScreen(tester, size: const Size(360, 640), textScale: 2);
      final settings = AppSettings(
        onboardingDone: true,
        category: LicenceCategory.b,
        language: lang,
      );
      final (_, arena) = await pumpDuelApp(
        tester,
        location: Routes.duels,
        settings: settings,
        prepare: (a) => a.rank = 4,
      );
      await tester.scrollUntilVisible(key('duel-start'), 200);
      await tap(tester, key('duel-start'));
      arena.waitedMs = 20000;
      await poll(tester);
      arena.opponentJoins();
      await poll(tester);
      expect(find.byType(AnswerOption), findsWidgets);
      arena.finish('draw', after: 1000);
      await poll(tester);
      expect(key('duel-outcome'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await close(tester);
    });
  }
}
