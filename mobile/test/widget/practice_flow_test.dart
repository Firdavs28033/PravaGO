import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pravago/app/config/app_config.dart';
import 'package:pravago/app/router/routes.dart';
import 'package:pravago/core/widgets/answer_option.dart';
import 'package:pravago/features/practice/data/attempts_repository.dart';
import 'package:pravago/features/practice/domain/content.dart';

import '../helpers/pump_app.dart';

/// "Airplane mode" integration tests: the API client fails every request
/// (see `offlineDio`), and all content comes from the signed pack on disk.
void main() {
  /// Pack loading and SQLite run real I/O; let it finish between frames.
  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 6; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 30)),
      );
      await tester.pump(const Duration(milliseconds: 300));
    }
  }

  /// Answers every question, picking option [pick] (wrapped), then
  /// presses "next" until the result screen appears.
  Future<void> answerAll(
    WidgetTester tester, {
    required int Function(int i) pick,
  }) async {
    for (var i = 0; find.byType(AnswerOption).evaluate().isNotEmpty; i++) {
      final options = tester
          .widgetList<AnswerOption>(find.byType(AnswerOption))
          .toList();
      expect(options.every((o) => o.state == AnswerState.neutral), isTrue);
      final target = find.byType(AnswerOption).at(pick(i) % options.length);
      await tester.ensureVisible(target);
      await tester.tap(target);
      await tester.pump();
      final states = tester
          .widgetList<AnswerOption>(find.byType(AnswerOption))
          .map((o) => o.state);
      expect(states, contains(AnswerState.correct));
      expect(states.where((s) => s == AnswerState.wrong).length, lessThan(2));
      await tester.runAsync(() async {}); // attempt write
      final next = find.byType(FilledButton).last;
      await tester.ensureVisible(next);
      await tester.tap(next);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pump();
    }
  }

  testWidgets('topic test runs fully offline and feeds mistakes review', (
    tester,
  ) async {
    setScreen(tester);
    final attempts = MemoryAttemptsRepository();
    await pumpApp(tester, location: Routes.learn, attempts: attempts);

    await tester.scrollUntilVisible(
      find.text('Mavzular boʻyicha testlar'),
      200,
    );
    await tester.tap(find.text('Mavzular boʻyicha testlar'));
    await settle(tester);
    expect(find.text('Yoʻl belgilari'), findsWidgets);
    expect(
      find.text('Sinov kontenti: bu haqiqiy imtihon savollari emas'),
      findsOneWidget,
    );

    await tester.tap(find.text('Yoʻl belgilari').first);
    await settle(tester);
    // 20 questions in the topic: 10 or all of them (FR-T-1).
    expect(find.byKey(const ValueKey('topic-length-20')), findsNothing);
    await tester.tap(find.byKey(const ValueKey('topic-length-0')));
    await settle(tester);
    expect(find.text('1 / 20'), findsOneWidget);

    await answerAll(tester, pick: (i) => i);
    await settle(tester);
    expect(find.text('Natija'), findsOneWidget);
    expect(attempts.attempts, hasLength(20));
    expect(attempts.attempts.map((a) => a.revisionId).toSet(), hasLength(20));
    final wrong = attempts.attempts.where((a) => !a.isCorrect).length;
    expect(find.text('${20 - wrong} / 20'), findsOneWidget);
    expect(wrong, greaterThan(0));

    // Mistakes review lists exactly the wrong answers.
    await tester.tap(find.text('Xatolarni takrorlash'));
    await settle(tester);
    expect(find.text('Takrorlash kerak: $wrong ta savol'), findsOneWidget);

    await tester.tap(find.widgetWithText(FilledButton, 'Xatolarni takrorlash'));
    await settle(tester);
    expect(find.text('1 / $wrong'), findsOneWidget);
    expect(
      attempts.attempts.where((a) => a.mode == PracticeMode.mistakes),
      isEmpty,
    );
  });

  testWidgets('tickets list loads offline and a ticket has 20 questions', (
    tester,
  ) async {
    setScreen(tester);
    await pumpApp(tester, location: Routes.tickets);
    await settle(tester);
    expect(find.text('[SYNTHETIC] Bilet 1'), findsOneWidget);
    expect(find.text('Hali yechilmagan'), findsWidgets);
    await tester.tap(find.text('[SYNTHETIC] Bilet 1'));
    await settle(tester);
    expect(find.text('1 / 20'), findsOneWidget);
  });

  testWidgets('closing a started quiz asks first; answers stay saved', (
    tester,
  ) async {
    setScreen(tester);
    final attempts = MemoryAttemptsRepository();
    await pumpApp(tester, location: Routes.tickets, attempts: attempts);
    await settle(tester);
    await tester.tap(find.text('[SYNTHETIC] Bilet 1'));
    await settle(tester);

    // Nothing answered yet: closes without a question.
    await tester.tap(find.byTooltip('Testni yopish'));
    await settle(tester);
    expect(find.text('Testdan chiqasizmi?'), findsNothing);
    expect(find.text('[SYNTHETIC] Bilet 1'), findsOneWidget);

    await tester.tap(find.text('[SYNTHETIC] Bilet 1'));
    await settle(tester);
    final option = find.byType(AnswerOption).first;
    await tester.ensureVisible(option);
    await tester.tap(option);
    await tester.pump();
    await tester.runAsync(() async {});

    await tester.tap(find.byTooltip('Testni yopish'));
    await tester.pumpAndSettle();
    expect(find.text('Testdan chiqasizmi?'), findsOneWidget);
    await tester.tap(find.byKey(const Key('quiz-leave-cancel')));
    await tester.pumpAndSettle();
    expect(find.text('1 / 20'), findsOneWidget);

    await tester.tap(find.byTooltip('Testni yopish'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('quiz-leave-confirm')));
    await settle(tester);
    expect(find.text('[SYNTHETIC] Bilet 1'), findsOneWidget);
    expect(attempts.attempts, hasLength(1));
  });

  testWidgets('signs encyclopedia opens a sign offline', (tester) async {
    setScreen(tester);
    await pumpApp(tester, location: Routes.signs);
    await settle(tester);
    expect(find.text('Ogohlantiruvchi belgilar'), findsOneWidget);
    await tester.tap(find.text('[SYNTHETIC] Ogohlantiruvchi belgi 1.1'));
    await settle(tester);
    expect(find.text('SINTETIK'), findsOneWidget);
    expect(find.textContaining('namuna'), findsWidgets);
  });

  testWidgets('production build shows "no content" instead of synthetic data', (
    tester,
  ) async {
    setScreen(tester);
    await pumpApp(tester, config: AppConfig.prod(), location: Routes.topics);
    await settle(tester);
    expect(find.text('Oʻquv materiallari hali yoʻq'), findsOneWidget);
    expect(find.textContaining('[SYNTHETIC]'), findsNothing);
  });

  testWidgets('learn hub enables the built features only', (tester) async {
    setScreen(tester);
    await pumpApp(tester, location: Routes.learn);
    // Every smart-learning entry is live (no "Tez kunda" badge on them).
    for (final key in [
      'learn-plan',
      'learn-review',
      'learn-smart',
      'learn-quick',
      'learn-repeated',
      'learn-placement',
    ]) {
      await tester.scrollUntilVisible(find.byKey(ValueKey(key)), 200);
      expect(
        find.descendant(
          of: find.byKey(ValueKey(key)),
          matching: find.text('Tez kunda'),
        ),
        findsNothing,
      );
    }
    // Journey (P1) and Traffic Lab (Phase 7) are still to come.
    var soon = 0;
    await tester.scrollUntilVisible(find.text('Imtihon simulyatori'), 200);
    soon += find.text('Tez kunda').evaluate().length;
    await tester.scrollUntilVisible(find.text('Interaktiv chorrahalar'), -200);
    soon += find.text('Tez kunda').evaluate().length;
    expect(soon, greaterThanOrEqualTo(2));
  });
}
