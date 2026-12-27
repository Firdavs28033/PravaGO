import 'dart:async';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pravago/app/router/routes.dart';
import 'package:pravago/core/db/app_database.dart';
import 'package:pravago/core/widgets/answer_option.dart';
import 'package:pravago/features/account/data/sync_store.dart';
import 'package:pravago/features/account/data/token_store.dart';
import 'package:pravago/features/account/presentation/account_providers.dart';
import 'package:pravago/features/ai_tutor/domain/ai_models.dart';
import 'package:pravago/features/settings/domain/app_settings.dart';

import '../helpers/ai_samples.dart';
import '../helpers/fake_api.dart';
import '../helpers/pump_app.dart';

void main() {
  late FakeApi server;
  setUp(() => server = FakeApi());

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 6; i++) {
      await tester.runAsync(() => Future<void>.delayed(Duration.zero));
      await tester.pump(const Duration(milliseconds: 300));
    }
  }

  Future<void> open(
    WidgetTester tester, {
    bool signedIn = true,
    AiQuestionContext? about,
    AppLanguage language = AppLanguage.uzLatin,
    double textScale = 1,
    Size size = const Size(412, 915),
  }) async {
    setScreen(tester, textScale: textScale, size: size);
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    await pumpApp(
      tester,
      location: Routes.home,
      settings: AppSettings(
        onboardingDone: true,
        category: LicenceCategory.b,
        language: language,
      ),
      api: server.dio(),
      tokens: MemoryTokenStore(signedIn ? signIn(server) : null),
      extraOverrides: [syncStoreProvider.overrideWithValue(SyncStore(db))],
    );
    final context = tester.element(find.byType(Scaffold).first);
    unawaited(GoRouter.of(context).push(Routes.aiTutor, extra: about));
    await settle(tester);
  }

  Future<void> ask(WidgetTester tester, String text) async {
    await tester.enterText(find.byKey(const ValueKey('ai-input')), text);
    await tester.tap(find.byKey(const ValueKey('ai-send')));
    await settle(tester);
  }

  testWidgets('explains a wrong answer, labelled as unreviewed AI', (
    tester,
  ) async {
    server.aiExplanation = (200, explanationJson());
    await open(tester, about: sampleWrong);
    expect(find.text('Nega mening javobim notoʻgʻri?'), findsOneWidget);
    expect(find.text('AI izohi — tekshirilmagan'), findsOneWidget);
    expect(find.text('Tasdiqlangan izoh'), findsNothing);
    expect(
      find.textContaining('Javob: Oʻngdagi avtomobil', findRichText: true),
      findsOneWidget,
    );
    expect(find.text('SYN-QOIDA, 3-band'), findsOneWidget);
    expect(find.text('Bugun qolgan AI savollar: 2/3'), findsOneWidget);
  });

  testWidgets('reviewed text has the reviewed label', (tester) async {
    server.aiExplanation = (200, explanationJson(source: 'reviewed'));
    await open(tester, about: sampleWrong);
    expect(find.text('Tasdiqlangan izoh'), findsOneWidget);
    expect(find.text('AI izohi — tekshirilmagan'), findsNothing);
  });

  testWidgets('ask, get an answer and report it', (tester) async {
    server.aiMessage = (200, messageJson());
    await open(tester);
    await ask(tester, 'Kim birinchi oʻtadi?');
    expect(find.text('Kim birinchi oʻtadi?'), findsOneWidget);
    expect(find.text('AI izohi — tekshirilmagan'), findsOneWidget);

    final report = find.byKey(const ValueKey('ai-report'));
    await tester.ensureVisible(report);
    await tester.pumpAndSettle();
    await tester.tap(report);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('ai-reason-outdated')));
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('ai-report-send')));
    await tester.pumpAndSettle();
    await settle(tester);
    expect(server.calls.last, 'POST ai/explanations/msg-1/flags');
    expect(server.aiBodies.last, {
      'target_type': 'ai_user',
      'reason': 'outdated',
    });
    expect(find.text('Xabar yuborildi'), findsOneWidget);
  });

  testWidgets('no evidence: says so and shows no answer', (tester) async {
    server.aiMessage = (
      200,
      messageJson(fallback: 'insufficient_evidence', refs: false),
    );
    await open(tester);
    await ask(tester, 'Ob-havo qanday?');
    expect(find.textContaining('ishonchli asos topilmadi'), findsOneWidget);
    expect(find.text('Tasdiqlangan izoh'), findsNothing);
    expect(find.byKey(const ValueKey('ai-report')), findsNothing);
  });

  testWidgets('no AI connected: honest notice and matching rules', (
    tester,
  ) async {
    server
      ..aiAvailable = false
      ..aiMessage = (200, messageJson(fallback: 'ai_unavailable'));
    await open(tester);
    expect(find.byKey(const ValueKey('ai-not-connected')), findsOneWidget);
    expect(find.byKey(const ValueKey('ai-quota')), findsNothing);
    await ask(tester, 'Teng chorrahada kim oʻtadi?');
    expect(find.text('Savolingizga yaqin qoidalar:'), findsOneWidget);
    expect(find.text('AI izohi — tekshirilmagan'), findsNothing);
  });

  testWidgets('network failure can be retried', (tester) async {
    await open(tester);
    server.offline = true;
    await ask(tester, 'Savol');
    expect(
      find.text('Serverga ulanib boʻlmadi. Internetni tekshiring.'),
      findsOneWidget,
    );
    server
      ..offline = false
      ..aiMessage = (200, messageJson());
    await tester.tap(find.byKey(const ValueKey('ai-retry')));
    await settle(tester);
    expect(find.text('AI izohi — tekshirilmagan'), findsOneWidget);
  });

  testWidgets('guest: reviewed text, sign-in prompt, no request', (
    tester,
  ) async {
    await open(tester, signedIn: false, about: sampleWrong);
    expect(find.text('Tasdiqlangan izoh'), findsOneWidget);
    expect(find.byKey(const ValueKey('ai-input')), findsNothing);
    expect(server.calls, isEmpty);
    await tester.ensureVisible(find.byKey(const ValueKey('ai-sign-in')));
    await tester.tap(find.byKey(const ValueKey('ai-sign-in')));
    await tester.pumpAndSettle();
    expect(find.text('Telegram orqali kirish'), findsOneWidget);
  });

  testWidgets('home tile and practice feedback open the instructor', (
    tester,
  ) async {
    setScreen(tester);
    await pumpApp(tester, location: Routes.home);
    await tester.tap(find.text('AI instruktor'));
    await settle(tester);
    expect(
      find.text('Yoʻl harakati qoidalari boʻyicha savol bering'),
      findsOneWidget,
    );
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();

    final context = tester.element(find.byType(Scaffold).first);
    GoRouter.of(context).go(Routes.practice('smart', 'all', title: 'T'));
    await settle(tester);
    expect(find.byKey(const ValueKey('ask-ai')), findsNothing);
    await tester.tap(find.byType(AnswerOption).first);
    await tester.pump(const Duration(milliseconds: 400));
    final askAi = find.byKey(const ValueKey('ask-ai'));
    await tester.scrollUntilVisible(
      askAi,
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(askAi);
    await settle(tester);
    expect(find.text('Tasdiqlangan izoh'), findsOneWidget);
    // Going back returns to the same unfinished practice run.
    await tester.tap(find.byType(BackButton));
    await settle(tester);
    expect(find.byType(AnswerOption), findsWidgets);
  });

  for (final (language, label) in [
    (AppLanguage.uzLatin, 'AI izohi — tekshirilmagan'),
    (AppLanguage.uzCyrillic, 'AI изоҳи — текширилмаган'),
    (AppLanguage.russian, 'Ответ ИИ — не проверен'),
  ]) {
    testWidgets('fits a small screen with large text: ${language.name}', (
      tester,
    ) async {
      server.aiExplanation = (200, explanationJson());
      await open(
        tester,
        about: sampleWrong,
        language: language,
        textScale: 2,
        size: const Size(320, 640),
      );
      expect(tester.takeException(), isNull);
      expect(find.text(label), findsOneWidget);
      await tester.ensureVisible(find.byKey(const ValueKey('ai-report')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('ai-report')));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('meets tap target and label guidelines', (tester) async {
    final handle = tester.ensureSemantics();
    server.aiExplanation = (200, explanationJson());
    await open(tester, about: sampleWrong);
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    handle.dispose();
  });
}
