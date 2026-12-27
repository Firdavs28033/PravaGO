import 'dart:io';
import 'dart:math';

import 'package:dio/dio.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:pravago/app/app.dart';
import 'package:pravago/app/config/app_config.dart';
import 'package:pravago/app/providers.dart';
import 'package:pravago/app/router/app_router.dart';
import 'package:pravago/core/content/content_pack_service.dart';
import 'package:pravago/core/content/content_providers.dart';
import 'package:pravago/core/content/content_updater.dart';
import 'package:pravago/core/content/pack_verifier.dart';
import 'package:pravago/core/network/api_client.dart';
import 'package:pravago/core/widgets/answer_option.dart';
import 'package:pravago/features/account/data/token_store.dart';
import 'package:pravago/features/account/presentation/account_providers.dart';
import 'package:pravago/features/dev_gallery/dev_routes.dart';
import 'package:pravago/features/exam/data/exam_history_repository.dart';
import 'package:pravago/features/exam/presentation/exam_providers.dart';
import 'package:pravago/features/exam/presentation/exam_screen.dart';
import 'package:pravago/features/keywords/data/keywords_repository.dart';
import 'package:pravago/features/keywords/presentation/keywords_providers.dart';
import 'package:pravago/features/learning/data/plan_repository.dart';
import 'package:pravago/features/learning/presentation/learning_providers.dart';
import 'package:pravago/features/practice/data/attempts_repository.dart';
import 'package:pravago/features/practice/data/marathon_repository.dart';
import 'package:pravago/features/practice/data/saved_questions_repository.dart';
import 'package:pravago/features/practice/presentation/practice_providers.dart';
import 'package:pravago/features/settings/data/settings_repository.dart';
import 'package:pravago/features/settings/domain/app_settings.dart';
import 'package:pravago/features/settings/presentation/settings_controller.dart';

/// In-memory settings store so widget tests need no database I/O.
class FakeSettingsRepository implements SettingsRepository {
  AppSettings? saved;

  @override
  Future<AppSettings> load() async => saved ?? const AppSettings();

  @override
  Future<void> save(AppSettings s) async => saved = s;
}

/// Reads the signed dev starter pack straight from `assets/` (flavour
/// assets are not bundled under `flutter test`).
class FilePackSource implements BundledPackSource {
  FilePackSource([this.basePath = 'assets/content/dev/4']);

  final String basePath;

  @override
  Future<RawPack?> load() async => RawPack(
    manifest: File('$basePath.manifest.json').readAsBytesSync(),
    signature: File('$basePath.sig').readAsStringSync().trim(),
    sqlite: File('$basePath.sqlite').readAsBytesSync(),
  );
}

/// Fixed "now" inside the dev pack's validity window.
final testNow = DateTime.utc(2026, 12, 20);

/// Pack service for [config] reading the real signed dev pack, installing
/// into a fresh temp directory.
ContentPackService testPackService(
  AppConfig config, {
  PackFloorStore? floor,
  Directory? dir,
  BundledPackSource? bundled,
  RevocationList revocations = RevocationList.empty,
  DateTime? now,
}) {
  final target = dir ?? Directory.systemTemp.createTempSync('pravago_pack');
  return ContentPackService(
    verifier: PackVerifier(rootPublicKeys: config.contentRootKeys),
    channel: config.contentChannel,
    allowSynthetic: config.allowsSyntheticContent,
    allowUnreviewed: config.allowsUnreviewedContent,
    appVersion: kAppVersion,
    floorStore: floor ?? MemoryPackFloorStore(),
    directory: () async => target,
    bundled: bundled ?? FilePackSource(),
    revocations: revocations,
    clock: () => now ?? testNow,
  );
}

/// Dio that fails every request: proves a flow works with no network.
Dio offlineDio() => Dio()..httpClientAdapter = _NoNetworkAdapter();

class _NoNetworkAdapter implements HttpClientAdapter {
  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<List<int>>? requestStream,
    Future<void>? cancelFuture,
  ) => throw StateError('Network used in an offline test: ${options.uri}');

  @override
  void close({bool force = false}) {}
}

/// Answers update checks from a script, without file or network I/O.
class FakeContentUpdater implements ContentUpdater {
  FakeContentUpdater([
    this.results = const [ContentUpdateResult(ContentUpdateOutcome.offline)],
  ]);

  /// One per call; the last one repeats.
  final List<ContentUpdateResult> results;

  /// `allowLarge` of every call.
  final List<bool> calls = [];

  @override
  Future<ContentUpdateResult> check({
    required int currentVersion,
    required bool allowLarge,
  }) async {
    calls.add(allowLarge);
    return results[min(calls.length, results.length) - 1];
  }
}

/// Sets a phone-sized logical viewport for the test.
void setScreen(
  WidgetTester tester, {
  Size size = const Size(412, 915),
  double dpr = 2,
  double textScale = 1,
}) {
  tester.view.physicalSize = size * dpr;
  tester.view.devicePixelRatio = dpr;
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
}

/// Pumps the full app. With [location], jumps straight to that route.
Future<FakeSettingsRepository> pumpApp(
  WidgetTester tester, {
  AppSettings settings = const AppSettings(
    onboardingDone: true,
    category: LicenceCategory.b,
  ),
  AppConfig? config,
  String? location,
  AttemptsRepository? attempts,
  ContentPackService? packService,
  ExamHistoryRepository? exams,
  PlanRepository? plans,
  SavedQuestionsRepository? saved,
  MarathonRepository? marathon,
  KnownKeywordsRepository? keywords,
  ContentUpdater? updater,
  DateTime Function()? now,
  Dio? api,
  TokenStore? tokens,
  List<Override> extraOverrides = const [],
}) async {
  final repo = FakeSettingsRepository()..saved = settings;
  final cfg = config ?? AppConfig.dev();
  final service = packService ?? testPackService(cfg);
  // Verify and open the pack with real I/O up front, like bootstrap would
  // before the first content screen; the widget tree then reads it.
  final content = (await tester.runAsync(service.load))!;
  addTearDown(() async {
    await tester.runAsync(() async => content.database?.close());
  });
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        appConfigProvider.overrideWithValue(cfg),
        databaseProvider.overrideWith(
          (ref) => throw StateError('no DB in widget tests'),
        ),
        settingsRepositoryProvider.overrideWithValue(repo),
        initialSettingsProvider.overrideWithValue(settings),
        extraRoutesProvider.overrideWithValue(cfg.isDev ? devRoutes : const []),
        contentPackServiceProvider.overrideWithValue(service),
        contentStateProvider.overrideWith((ref) async => content),
        attemptsRepositoryProvider.overrideWithValue(
          attempts ?? MemoryAttemptsRepository(),
        ),
        apiClientProvider.overrideWithValue(api ?? offlineDio()),
        tokenStoreProvider.overrideWithValue(tokens ?? MemoryTokenStore()),
        examHistoryRepositoryProvider.overrideWithValue(
          exams ?? MemoryExamHistoryRepository(),
        ),
        savedQuestionsRepositoryProvider.overrideWithValue(
          saved ?? MemorySavedQuestionsRepository(),
        ),
        marathonRepositoryProvider.overrideWithValue(
          marathon ?? MemoryMarathonRepository(),
        ),
        knownKeywordsRepositoryProvider.overrideWithValue(
          keywords ?? MemoryKnownKeywordsRepository(),
        ),
        contentUpdaterProvider.overrideWithValue(
          updater ?? FakeContentUpdater(),
        ),
        planRepositoryProvider.overrideWithValue(
          plans ?? MemoryPlanRepository(),
        ),
        nowProvider.overrideWithValue(now ?? () => testNow),
        examRandomProvider.overrideWithValue(() => Random(7)),
        ...extraOverrides,
      ],
      child: const PravaGoApp(),
    ),
  );
  if (location != null) {
    containerOf(tester).read(routerProvider).go(location);
    await tester.pumpAndSettle();
  }
  return repo;
}

ProviderContainer containerOf(WidgetTester tester) =>
    ProviderScope.containerOf(tester.element(find.byType(PravaGoApp)));

/// Ids of the correct options of every category B question in the pack.
Future<Set<String>> correctOptionIds(WidgetTester tester) async {
  final ids = await tester.runAsync(() async {
    final repo = (await containerOf(tester)
        .read(contentRepositoryProvider.future))!;
    final questions = await repo.questionsByQuestionId(
      await repo.categoryQuestionIds(LicenceCategory.b),
    );
    return {for (final q in questions) q.correct.id};
  });
  return ids!;
}

/// Taps the correct, or the first wrong, option of the question on screen.
Future<void> tapAnswer(
  WidgetTester tester,
  Set<String> correctIds, {
  required bool correct,
}) async {
  final option = find.byWidgetPredicate(
    (w) =>
        w is AnswerOption &&
        correctIds.contains((w.key! as ValueKey<String>).value) == correct,
  );
  await tester.ensureVisible(option.first);
  await tester.pump();
  await tester.tap(option.first);
  await tester.pump();
}

/// Drains the splash timer so no timers are pending when a test ends.
Future<void> passSplash(WidgetTester tester) async {
  await tester.pump(const Duration(seconds: 2));
  await tester.pumpAndSettle();
}

/// Exposes the root widget type for golden finders.
abstract final class PravaGoAppFinder {
  static const type = PravaGoApp;
}

/// Decodes on-screen asset images (real async I/O) so goldens include them.
Future<void> precacheImages(WidgetTester tester) async {
  await tester.runAsync(() async {
    for (final e in find.byType(Image).evaluate()) {
      await precacheImage((e.widget as Image).image, e);
    }
  });
  await tester.pump();
}
