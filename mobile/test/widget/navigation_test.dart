import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pravago/app/config/app_config.dart';
import 'package:pravago/app/router/routes.dart';

import '../helpers/pump_app.dart';

void main() {
  testWidgets('all four tabs open their screens', (tester) async {
    setScreen(tester);
    await pumpApp(tester, location: Routes.home);
    expect(find.text('Xush kelibsiz!'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('tab-learn')));
    await tester.pumpAndSettle();
    expect(
      find.text('Mavzular, yoʻl belgilari va interaktiv mashqlar'),
      findsOneWidget,
    );

    await tester.tap(find.byKey(const ValueKey('tab-stats')));
    await tester.pumpAndSettle();
    expect(find.text('Mening natijalarim'), findsOneWidget);
    expect(find.text('Hali natijalar yoʻq'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('tab-profile')));
    await tester.pumpAndSettle();
    expect(find.text('Mehmon'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('tab-home')));
    await tester.pumpAndSettle();
    expect(find.text('Xush kelibsiz!'), findsOneWidget);
  });

  testWidgets('home shows honest empty states, no invented scores', (
    tester,
  ) async {
    setScreen(tester);
    await pumpApp(tester, location: Routes.home);
    expect(find.text('Hali baholanmagan'), findsOneWidget);
    // Nothing answered yet: topic progress is a true 0 %, never more.
    expect(
      tester
          .widgetList<Text>(find.textContaining('%', skipOffstage: false))
          .map((t) => t.data),
      everyElement('0%'),
    );
    // Readiness is always worded as a learning estimate (D-DS-3).
    expect(
      find.text('Taxminiy oʻquv bahosi — imtihondan oʻtish kafolati emas'),
      findsOneWidget,
    );
    // Topic tests, tickets and the exam simulator work; only the AI mentor
    // is still marked "Tez kunda".
    expect(find.text('Tez kunda'), findsOneWidget);
  });

  testWidgets('dev gallery is reachable in dev and labelled synthetic', (
    tester,
  ) async {
    setScreen(tester);
    await pumpApp(tester, location: Routes.profile);
    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('open-dev-gallery')),
      200,
    );
    // Centre it so the bottom navigation bar does not cover it.
    await Scrollable.ensureVisible(
      tester.element(find.byKey(const ValueKey('open-dev-gallery'))),
      alignment: 0.5,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('open-dev-gallery')));
    await tester.pumpAndSettle();
    expect(find.text('SINTETIK'), findsWidgets);
    expect(find.textContaining('[SYNTHETIC]'), findsWidgets);
  });

  testWidgets('prod build has no dev gallery entry or DEV banner', (
    tester,
  ) async {
    setScreen(tester);
    await pumpApp(tester, config: AppConfig.prod(), location: Routes.profile);
    expect(find.byKey(const ValueKey('open-dev-gallery')), findsNothing);
    expect(find.text('DEV'), findsNothing);
  });
}
