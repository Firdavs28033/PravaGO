import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pravago/features/practice/domain/content.dart';
import 'package:pravago/features/practice/presentation/widgets/question_image.dart';
import 'package:pravago/l10n/gen/app_localizations.dart';

/// 96x54 plain-colour WebP.
final _webp = base64Decode(
  'UklGRiQAAABXRUJQVlA4TBcAAAAvX0ANAAdQoz61vP8BICH8ny9F9D81BAA=',
);
final _svg = Uint8List.fromList(
  utf8.encode('<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 2 1"/>'),
);

Future<void> _pump(
  WidgetTester tester,
  Uint8List bytes, {
  String alt = 'Rasm tavsifi',
}) async {
  await tester.pumpWidget(
    MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: Center(
          child: SizedBox(
            width: 320,
            child: QuestionImage(
              media: MediaItem(id: 'm', bytes: bytes, alt: alt),
            ),
          ),
        ),
      ),
    ),
  );
}

void main() {
  test('detects WebP by content', () {
    expect(isWebp(_webp), isTrue);
    expect(isWebp(_svg), isFalse);
    expect(isWebp(Uint8List(3)), isFalse);
  });

  testWidgets('WebP is shown whole, at display resolution', (tester) async {
    final semantics = tester.ensureSemantics();
    await tester.runAsync(() async {
      await _pump(tester, _webp);
      await precacheImage(
        tester.widget<Image>(find.byType(Image)).image,
        tester.element(find.byType(Image)),
      );
    });
    await tester.pump();
    expect(tester.takeException(), isNull);
    final image = tester.widget<Image>(find.byType(Image));
    expect(image.fit, BoxFit.contain);
    expect(
      (image.image as ResizeImage).width,
      320 * tester.view.devicePixelRatio,
    );
    // 16:9 at full width: no cropping, no letterbox.
    expect(tester.getSize(find.byType(Image)), const Size(320, 180));
    expect(find.bySemanticsLabel('Rasm tavsifi'), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('a picture without a description is still announced', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await _pump(tester, _webp, alt: '');
    final l = AppLocalizations.of(tester.element(find.byType(QuestionImage)));
    expect(find.bySemanticsLabel(l.questionImageUndescribed), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('SVG scenes keep their renderer', (tester) async {
    await _pump(tester, _svg);
    expect(find.byType(SvgPicture), findsOneWidget);
    expect(find.byType(Image), findsNothing);
  });

  testWidgets('a broken image shows its description', (tester) async {
    final broken = Uint8List.fromList([..._webp.take(20), 0, 0]);
    await tester.runAsync(() async {
      await _pump(tester, broken);
      await Future<void>.delayed(const Duration(milliseconds: 200));
    });
    await tester.pump();
    expect(find.text('Rasm tavsifi'), findsOneWidget);
  });
}
