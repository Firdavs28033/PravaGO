import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pravago/app/router/routes.dart';
import 'package:pravago/features/settings/domain/app_settings.dart';

import '../helpers/pump_app.dart';

const _screens = [
  Routes.language,
  Routes.onboarding,
  Routes.category,
  Routes.home,
  Routes.learn,
  Routes.stats,
  Routes.profile,
  Routes.devGallery,
  Routes.topics,
  Routes.marathon,
  Routes.saved,
  Routes.search,
];

void main() {
  // Smallest common Android phone (320 x 568 dp) with enlarged text: any
  // RenderFlex overflow throws and fails the test.
  for (final lang in AppLanguage.values) {
    for (final route in _screens) {
      testWidgets('no overflow on 320x568 @1.3x text: $route (${lang.code})', (
        tester,
      ) async {
        setScreen(tester, size: const Size(320, 568), dpr: 2, textScale: 1.3);
        await pumpApp(
          tester,
          settings: AppSettings(
            onboardingDone: true,
            category: LicenceCategory.b,
            language: lang,
          ),
          location: route,
        );
        expect(tester.takeException(), isNull);
      });
    }
  }

  for (final route in [
    Routes.home,
    Routes.learn,
    Routes.stats,
    Routes.profile,
    Routes.language,
    Routes.category,
    Routes.marathon,
    Routes.saved,
    Routes.search,
  ]) {
    testWidgets('a11y guidelines: $route', (tester) async {
      setScreen(tester);
      final handle = tester.ensureSemantics();
      await pumpApp(tester, location: route);
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      // textContrastGuideline is not used: it samples rendered pixels and
      // reports false positives on anti-aliased real-font glyphs. Colour
      // contrast is verified on the design tokens in test/unit/contrast_test.dart.
      handle.dispose();
    });
  }
}
