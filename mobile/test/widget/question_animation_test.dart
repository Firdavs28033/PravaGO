import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pravago/app/router/app_router.dart';
import 'package:pravago/app/router/routes.dart';
import 'package:pravago/core/content/content_database.dart';
import 'package:pravago/core/content/content_pack_service.dart';
import 'package:pravago/core/widgets/answer_option.dart';
import 'package:pravago/features/practice/data/attempts_repository.dart';
import 'package:pravago/features/practice/presentation/animation/scene_player.dart';
import 'package:pravago/features/practice/presentation/widgets/question_image.dart';
import 'package:pravago/features/settings/domain/app_settings.dart';

import '../helpers/animated_pack.dart';
import '../helpers/pack_signer.dart';
import '../helpers/pump_app.dart';

/// Animated explanations in the real quiz and exam screens. As in the other
/// flow tests every network request fails, so all of this works offline.
void main() {
  late PackSigner signer;
  late RawPack pack;
  late Set<String> rightOptions;
  late String ticketId;
  final canvas = find.byKey(const ValueKey('scene-canvas'));
  final toggle = find.byKey(const ValueKey('scene-toggle'));
  final original = find.byKey(const ValueKey('scene-original'));

  setUpAll(() async {
    signer = await PackSigner.create();
    pack = await buildAnimatedPack(signer);
    final db = ContentDatabase(
      NativeDatabase(File('assets/content/dev/4.sqlite')),
      schemaVersion: 4,
    );
    rightOptions = {
      for (final r in await db.rows(
        'SELECT id FROM options WHERE is_correct = 1',
      ))
        r.read<String>('id'),
    };
    ticketId = (await db.rows(
      "SELECT id FROM tickets WHERE category_code = 'B' ORDER BY code LIMIT 1",
    )).single.read<String>('id');
    await db.close();
  });

  /// Lets SQLite and picture decoding finish; the clock moves 6 x [step].
  Future<void> settle(
    WidgetTester tester, [
    Duration step = const Duration(milliseconds: 100),
  ]) async {
    for (var i = 0; i < 6; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 30)),
      );
      await tester.pump(step);
    }
  }

  Future<MemoryAttemptsRepository> open(
    WidgetTester tester, {
    String? location,
    AppLanguage language = AppLanguage.uzLatin,
    bool reduced = false,
  }) async {
    final dir = Directory.systemTemp.createTempSync('animation_test');
    addTearDown(() => dir.deleteSync(recursive: true));
    final attempts = MemoryAttemptsRepository();
    await pumpApp(
      tester,
      location:
          location ??
          Routes.practice('ticket', ticketId, title: '[SYNTHETIC] Bilet 1'),
      attempts: attempts,
      packService: packServiceFor(signer, pack, dir: dir),
      settings: AppSettings(
        onboardingDone: true,
        category: LicenceCategory.b,
        language: language,
        reducedMotion: reduced,
      ),
    );
    await settle(tester);
    return attempts;
  }

  Future<void> answer(WidgetTester tester, {required bool right}) async {
    final options = find.byType(AnswerOption);
    final wanted = tester
        .widgetList<AnswerOption>(options)
        .toList()
        .indexWhere(
          (o) =>
              rightOptions.contains((o.key! as ValueKey<String>).value) ==
              right,
        );
    final target = options.at(wanted);
    await tester.ensureVisible(target);
    await tester.pump();
    await tester.tap(target);
    await settle(tester);
  }

  Future<void> next(WidgetTester tester) async {
    await tester.tap(find.byType(FilledButton).last);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump();
  }

  double time(WidgetTester tester) =>
      tester.widget<Slider>(find.byType(Slider)).value;

  for (final right in [true, false]) {
    testWidgets('a ${right ? 'right' : 'wrong'} answer starts the animation '
        'in place of the picture', (tester) async {
      setScreen(tester);
      final attempts = await open(tester);
      expect(find.byType(QuestionImage), findsOneWidget);
      expect(canvas, findsNothing);

      await answer(tester, right: right);
      expect(attempts.attempts.single.isCorrect, right);
      expect(canvas, findsOneWidget);
      expect(find.byType(QuestionImage), findsNothing);
      expect(find.text('[SYNTHETIC] izoh'), findsOneWidget);
      final t = time(tester);
      expect(t, greaterThan(0));
      await tester.pump(const Duration(milliseconds: 500));
      expect(time(tester), greaterThan(t));

      // Ends by itself, and nothing keeps animating.
      await tester.pumpAndSettle();
      expect(time(tester), 6);
      expect(find.byTooltip('Davom ettirish'), findsOneWidget);
      expect(attempts.attempts, hasLength(1));
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('pause, seek, replay and back to the picture', (tester) async {
    setScreen(tester);
    final attempts = await open(tester);
    await answer(tester, right: true);

    await tester.tap(toggle);
    await tester.pump();
    final paused = time(tester);
    await tester.pump(const Duration(seconds: 1));
    expect(time(tester), paused);
    await tester.tap(toggle);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(time(tester), greaterThan(paused));

    await tester.tapAt(tester.getCenter(find.byType(Slider)));
    await tester.pump();
    expect(time(tester), closeTo(3, .2));
    expect(find.text('2 / 2 · Qizil avtomobil'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('scene-replay')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(time(tester), lessThan(.5));
    expect(find.text('1 / 2 · Koʻk avtomobil'), findsOneWidget);

    await tester.ensureVisible(original);
    await tester.tap(original);
    await tester.pumpAndSettle(); // settles: the hidden animation is stopped
    expect(find.byType(QuestionImage), findsOneWidget);
    expect(canvas, findsNothing);
    await tester.tap(original);
    await tester.pump();
    expect(canvas, findsOneWidget);
    // Watching again is not answering again.
    expect(attempts.attempts, hasLength(1));
  });

  testWidgets('no animation, an unreadable one, a missing picture: the '
      'question works as before', (tester) async {
    setScreen(tester);
    final attempts = await open(tester);
    await answer(tester, right: true);
    for (var n = 2; n <= 4; n++) {
      await next(tester);
      expect(find.text('$n / 20'), findsOneWidget);
      expect(find.byType(QuestionImage), findsOneWidget);
      await answer(tester, right: n.isEven);
      expect(canvas, findsNothing);
      expect(find.byType(QuestionImage), findsOneWidget);
      expect(find.text('Izoh'), findsOneWidget);
      expect(tester.takeException(), isNull);
    }
    expect(attempts.attempts, hasLength(4));

    // Question 5 has no picture: its animation appears after the answer.
    await next(tester);
    expect(find.byType(QuestionImage), findsNothing);
    await answer(tester, right: true);
    expect(canvas, findsOneWidget);
    expect(original, findsNothing);
    final t = time(tester);
    await tester.tap(find.widgetWithText(ChoiceChip, 'Chapga'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    expect(time(tester), lessThan(t));
    expect(
      tester
          .widget<ChoiceChip>(find.widgetWithText(ChoiceChip, 'Chapga'))
          .selected,
      isTrue,
    );
  });

  testWidgets('moving on at once leaves no animation behind', (tester) async {
    setScreen(tester);
    final attempts = await open(tester);
    // Next is pressed before the pictures are even decoded.
    final option = find.byType(AnswerOption).first;
    await tester.ensureVisible(option);
    await tester.tap(option);
    await tester.pump();
    await next(tester);
    await settle(tester);
    expect(find.text('2 / 20'), findsOneWidget);
    expect(canvas, findsNothing);
    await tester.pumpAndSettle();
    expect(attempts.attempts, hasLength(1));
    expect(tester.takeException(), isNull);
  });

  testWidgets('with reduced effects it waits for the play button', (
    tester,
  ) async {
    setScreen(tester);
    await open(tester, reduced: true);
    // The splash screen has no delay then and leaves for Home first.
    containerOf(tester)
        .read(routerProvider)
        .go(Routes.practice('ticket', ticketId, title: 'Bilet 1'));
    await settle(tester);
    await answer(tester, right: true);
    expect(canvas, findsOneWidget);
    await tester.pump(const Duration(seconds: 1));
    expect(time(tester), 0);
    await tester.tap(toggle);
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(time(tester), closeTo(1, .1));
  });

  for (final language in AppLanguage.values) {
    testWidgets('fits a small screen with large text (${language.name})', (
      tester,
    ) async {
      setScreen(tester, size: const Size(320, 568), textScale: 1.5);
      await open(tester, language: language);
      await answer(tester, right: false);
      expect(tester.takeException(), isNull);
      expect(tester.getSize(canvas).aspectRatio, closeTo(900 / 620, .01));
      // Brought into view although the options are below the fold.
      await settle(tester);
      expect(tester.getTopLeft(canvas).dy, greaterThanOrEqualTo(0));
      // Every control can be reached above the "next" button.
      await tester.ensureVisible(original);
      await tester.pump();
      expect(
        tester.getBottomLeft(original).dy,
        lessThanOrEqualTo(tester.getTopLeft(find.byType(FilledButton)).dy),
      );
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('the exam shows animations only in the review at the end', (
    tester,
  ) async {
    setScreen(tester);
    final attempts = await open(tester, location: Routes.exam);
    final start = find.byType(FilledButton).last;
    await tester.ensureVisible(start);
    await tester.tap(start);
    await settle(tester);
    expect(find.text('25:00'), findsOneWidget);
    await tester.tap(find.byType(AnswerOption).first);
    await settle(tester);
    expect(find.byType(ScenePlayer), findsNothing);
    await tester.tap(find.byType(OutlinedButton).last);
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.byType(FilledButton),
      ),
    );
    await settle(tester);
    final recorded = attempts.attempts.length;

    final chip = find.text('1').last;
    await tester.scrollUntilVisible(
      chip,
      150,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(chip);
    await settle(tester);
    expect(canvas, findsOneWidget);
    expect(time(tester), greaterThan(0));
    await tester.pumpAndSettle();
    expect(attempts.attempts, hasLength(recorded));
  });
}
