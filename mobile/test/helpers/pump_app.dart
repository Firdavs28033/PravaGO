import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pravago/app/app.dart';
import 'package:pravago/app/config/app_config.dart';
import 'package:pravago/app/providers.dart';
import 'package:pravago/app/router/app_router.dart';
import 'package:pravago/features/dev_gallery/dev_routes.dart';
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
}) async {
  final repo = FakeSettingsRepository()..saved = settings;
  final cfg = config ?? AppConfig.dev();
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
