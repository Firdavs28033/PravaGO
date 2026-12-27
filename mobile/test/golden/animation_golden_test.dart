@Tags(['golden'])
library;

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pravago/app/router/routes.dart';
import 'package:pravago/core/content/content_pack_service.dart';
import 'package:pravago/core/widgets/answer_option.dart';
import 'package:pravago/features/practice/data/content_repository.dart';
import 'package:pravago/features/settings/domain/app_settings.dart';

import '../helpers/animated_pack.dart';
import '../helpers/pack_signer.dart';
import '../helpers/pump_app.dart';

/// Animated explanation after an answer. The scene is [SYNTHETIC] and its
/// vehicles are plain boxes: the real drawings are private content.
void main() {
  late PackSigner signer;
  late RawPack pack;

  setUpAll(() async {
    signer = await PackSigner.create();
    pack = await buildAnimatedPack(signer);
  });

  for (final (name, theme, language) in [
    ('light', ThemeModeSetting.light, AppLanguage.uzLatin),
    ('dark_ru', ThemeModeSetting.dark, AppLanguage.russian),
  ]) {
    testWidgets('quiz animation $name', (tester) async {
      setScreen(tester);
      final dir = Directory.systemTemp.createTempSync('animation_golden');
      addTearDown(() => dir.deleteSync(recursive: true));
      final service = packServiceFor(signer, pack, dir: dir);
      final ticket = (await tester.runAsync(() async {
        final state = await service.load();
        final repo = ContentRepository(state.database!, language: language);
        final id = (await repo.tickets(LicenceCategory.b)).first.id;
        await state.database!.close();
        return id;
      }))!;
      await pumpApp(
        tester,
        location: Routes.practice('ticket', ticket, title: '[SYNTHETIC] 1'),
        packService: service,
        settings: AppSettings(
          onboardingDone: true,
          category: LicenceCategory.b,
          themeMode: theme,
          language: language,
        ),
      );
      Future<void> settle() async {
        for (var i = 0; i < 6; i++) {
          await tester.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 40)),
          );
          await tester.pump(const Duration(milliseconds: 100));
        }
      }

      await settle();
      final option = find.byType(AnswerOption).first;
      await tester.ensureVisible(option);
      await tester.pump();
      await tester.tap(option);
      await settle();
      // Always the same moment, however long decoding took.
      tester.widget<Slider>(find.byType(Slider)).onChanged!(1.4);
      await tester.pumpAndSettle();
      await expectLater(
        find.byType(PravaGoAppFinder.type),
        matchesGoldenFile('goldens/quiz_animation_$name.png'),
      );
    });
  }
}
