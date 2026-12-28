import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pravago/app/router/app_router.dart';
import 'package:pravago/app/router/routes.dart';
import 'package:pravago/core/widgets/answer_option.dart';
import 'package:pravago/core/widgets/motion.dart';
import 'package:pravago/features/practice/presentation/practice_providers.dart';
import 'package:pravago/features/settings/domain/app_settings.dart';

import '../helpers/pump_app.dart';

Future<String> _firstTicket(WidgetTester tester) async {
  final tickets = await tester.runAsync(
    () => containerOf(tester).read(ticketsProvider.future),
  );
  return tickets!.first.id;
}

/// Vibration on a correct answer and the shake on a wrong one.
void main() {
  late List<Object?> haptics;

  Future<Set<String>> openTicket(
    WidgetTester tester, {
    bool hapticsOn = true,
    bool reducedMotion = false,
  }) async {
    setScreen(tester);
    haptics = [];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'HapticFeedback.vibrate') {
          haptics.add(call.arguments);
        }
        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );
    await pumpApp(
      tester,
      settings: AppSettings(
        onboardingDone: true,
        category: LicenceCategory.b,
        haptics: hapticsOn,
        reducedMotion: reducedMotion,
      ),
      location: Routes.home,
    );
    final ids = await correctOptionIds(tester);
    final ticket = await _firstTicket(tester);
    containerOf(tester)
        .read(routerProvider)
        .go(Routes.practice('ticket', ticket, title: 'Bilet'));
    for (var i = 0; i < 6; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 30)),
      );
      await tester.pump(const Duration(milliseconds: 300));
    }
    return ids;
  }

  /// Largest sideways shift of any answer option during the next 400 ms.
  Future<double> maxShift(WidgetTester tester) async {
    double shift() => tester
        .widgetList<Transform>(
          find.descendant(
            of: find.byType(PgShake),
            matching: find.byType(Transform),
          ),
        )
        .map((t) => t.transform.getTranslation().x.abs())
        .fold(0, (a, b) => a > b ? a : b);
    var most = 0.0;
    for (var i = 0; i < 20; i++) {
      await tester.pump(const Duration(milliseconds: 20));
      final s = shift();
      if (s > most) most = s;
    }
    expect(shift(), moreOrLessEquals(0, epsilon: 0.001)); // ends in place
    return most;
  }

  testWidgets('correct answer: light vibration, no shake', (tester) async {
    final ids = await openTicket(tester);
    await tapAnswer(tester, ids, correct: true);
    expect(haptics, ['HapticFeedbackType.lightImpact']);
    expect(await maxShift(tester), lessThan(0.001));
  });

  testWidgets('wrong answer: the chosen option shakes, no vibration', (
    tester,
  ) async {
    final ids = await openTicket(tester);
    await tapAnswer(tester, ids, correct: false);
    expect(haptics, isEmpty);
    expect(await maxShift(tester), greaterThan(2));
    expect(find.byType(AnswerOption), findsWidgets);
  });

  testWidgets('vibration can be switched off', (tester) async {
    final ids = await openTicket(tester, hapticsOn: false);
    await tapAnswer(tester, ids, correct: true);
    expect(haptics, isEmpty);
  });

  testWidgets('reduced motion: no shake', (tester) async {
    final ids = await openTicket(tester, reducedMotion: true);
    await tapAnswer(tester, ids, correct: false);
    expect(await maxShift(tester), lessThan(0.001));
  });
}
