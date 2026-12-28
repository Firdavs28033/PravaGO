import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pravago/app/router/routes.dart';
import 'package:pravago/features/practice/domain/content.dart';
import 'package:pravago/features/practice/presentation/practice_providers.dart';
import 'package:pravago/features/signs/presentation/signs_screen.dart';
import 'package:pravago/l10n/gen/app_localizations_uz.dart';

import '../helpers/pump_app.dart';
import '../helpers/signs.dart';

void main() {
  Future<void> open(WidgetTester tester, List<SignEntry> signs) async {
    setScreen(tester);
    await pumpApp(
      tester,
      location: Routes.signs,
      extraOverrides: [signsProvider.overrideWith((ref) async => signs)],
    );
  }

  final search = find.byKey(const ValueKey('signs-search'));
  final signs = [
    testSign('1.1', 'Temir yoʻl kesishmasi', group: 'warning'),
    testSign('3.2', 'Harakatlanish taqiqlangan'),
    testSign('8.1', 'Obyektgacha boʻlgan masofa', group: 'additional'),
  ];

  testWidgets('search narrows the signs and can be cleared', (tester) async {
    await open(tester, signs);
    expect(find.text('Qoʻshimcha axborot belgilari'), findsOneWidget);

    await tester.enterText(search, 'temir');
    await tester.pumpAndSettle();
    expect(find.text('1.1'), findsOneWidget);
    expect(find.text('3.2'), findsNothing);
    expect(find.text('Qoʻshimcha axborot belgilari'), findsNothing);

    await tester.tap(find.byTooltip('Tozalash'));
    await tester.pumpAndSettle();
    expect(find.text('3.2'), findsOneWidget);
  });

  testWidgets('a sign found by number opens with its number', (tester) async {
    await open(tester, signs);
    await tester.enterText(search, '3.2');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Harakatlanish taqiqlangan'));
    await tester.pumpAndSettle();
    expect(find.text('3.2 · Taqiqlovchi belgilar'), findsOneWidget);
  });

  testWidgets('says so when nothing matches', (tester) async {
    await open(tester, signs);
    await tester.enterText(search, 'zzz');
    await tester.pumpAndSettle();
    expect(find.text('Hech narsa topilmadi'), findsOneWidget);
  });

  testWidgets('a pack without signs explains the empty page', (tester) async {
    await open(tester, const []);
    expect(find.text('Belgilar hali yoʻq'), findsOneWidget);
    expect(search, findsNothing);
  });

  testWidgets('every committed drawing is readable by the app', (tester) async {
    final all = committedSigns();
    expect(all.length, greaterThan(250));
    final other = AppLocalizationsUz().signGroupOther;
    for (final s in all) {
      expect(signGroupLabel(AppLocalizationsUz(), s.group), isNot(other));
      final info = (await tester.runAsync(
        () => vg.loadPicture(SvgBytesLoader(s.media.bytes), null),
      ))!;
      expect(info.size.isEmpty, isFalse, reason: s.code);
      info.picture.dispose();
    }
  });
}
