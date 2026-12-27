import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:pravago/app/config/app_config.dart';
import 'package:pravago/features/practice/data/content_repository.dart';
import 'package:pravago/features/practice/domain/scene.dart';
import 'package:pravago/features/practice/presentation/animation/prepared_scene.dart';
import 'package:pravago/features/practice/presentation/animation/scene_path.dart';
import 'package:pravago/features/practice/presentation/animation/scene_player.dart';
import 'package:pravago/features/settings/domain/app_settings.dart';
import 'package:pravago/l10n/gen/app_localizations_uz.dart';

import '../helpers/animated_pack.dart';
import '../helpers/pack_signer.dart';
import '../helpers/pump_app.dart';

Scene _scene(Map<String, Object?> json) => Scene.parse(jsonEncode(json));

void main() {
  group('scene data', () {
    test('steps, length and captions', () {
      final s = _scene(sceneTwoSteps);
      expect((s.steps, s.seconds), (2, 6.0));
      expect([s.stepAt(0), s.stepAt(3), s.stepAt(6)], [1, 2, 2]);
      final l = AppLocalizationsUz();
      expect(scenePhaseText(l, s, 0), '1 / 2 · Koʻk avtomobil');
      expect(scenePhaseText(l, s, 4), '2 / 2 · Qizil avtomobil');
      final waiting = _scene({...sceneTwoSteps, 'phase': 'waitRed'});
      expect(scenePhaseText(l, waiting, 0), l.scenePhaseWaitRed);
      expect(scenePhaseText(l, waiting, 4), '2 / 2 · Qizil avtomobil');
    });

    test('an officer scene lasts until the last vehicle has left', () {
      expect(_scene(sceneRoutes).seconds, closeTo(3.8, 1e-9));
    });

    test('lists every picture at its widest', () {
      final s = _scene({
        ...sceneTwoSteps,
        'flags': ['reverse', 'sideReverse'],
      });
      expect(s.sprites, {
        'tree': 114,
        'sedan': 88,
        'blue': 88,
        'reverse-off': 64,
      });
    });

    test('anything unknown or missing is a FormatException', () {
      for (final bad in <Map<String, Object?>>[
        {
          ...sceneTwoSteps,
          'flags': ['flyingCars'],
        },
        {
          ...sceneTwoSteps,
          'lights': ['blue'],
        },
        {...sceneTwoSteps, 'kind': 'maze'},
        {...sceneTwoSteps}..remove('cars'),
        {...sceneRoutes}..remove('officer'),
        {
          ...sceneTwoSteps,
          'cars': [
            {'id': 'sedan', 'paths': <String>[], 'w': 88},
          ],
        },
        {
          ...sceneTwoSteps,
          'cars': [
            {
              'id': 'ufo',
              'paths': ['M0 0H9'],
              'w': 88,
            },
          ],
        },
      ]) {
        expect(() => _scene(bad), throwsFormatException, reason: '$bad');
      }
      expect(() => Scene.parse('[]'), throwsFormatException);
      expect(() => Scene.parse('{'), throwsFormatException);
    });
  });

  group('path', () {
    test('measures lines and curves', () {
      final p = ScenePath.parse('M10 20H110V-30');
      expect(p.length, closeTo(150, 1e-3));
      expect(p.at(100), const ui.Offset(110, 20));
      expect(p.at(999).dy, closeTo(-30, 1e-3));
      expect(p.angleAt(10), closeTo(0, 1e-6));
      expect(p.angleAt(120), closeTo(-1.5708, 1e-3));
      final q = ScenePath.parse('M0 0Q50 0 50 50C50 80 80 100 100 100L120 100');
      expect(q.at(q.length).dx, closeTo(120, 1e-2));
    });

    test('refuses what it cannot follow', () {
      for (final bad in ['', 'M0 0', 'H10', 'M0 0A5 5', 'M0 0Q1 2', 'M0 0h5']) {
        expect(() => ScenePath.parse(bad), throwsFormatException, reason: bad);
      }
    });
  });

  test('vehicles really move, and the choice of route matters', () async {
    final s = await PreparedScene.prepare(
      _scene(sceneRoutes),
      await testSprites(),
      pixelWidth: 450,
    );
    addTearDown(s.dispose);

    /// Mean position of the red box, in scene units; null when it has left.
    Future<ui.Offset?> car(double t, int route) async {
      final r = ui.PictureRecorder();
      s.paint(ui.Canvas(r), const ui.Size(450, 310), t: t, route: route);
      final image = await r.endRecording().toImage(450, 310);
      final data = (await image.toByteData())!;
      image.dispose();
      var (x, y, n) = (0, 0, 0);
      for (var i = 0; i < 450 * 310; i++) {
        if (data.getUint8(i * 4) > 170 &&
            data.getUint8(i * 4 + 1) < 50 &&
            data.getUint8(i * 4 + 2) < 50) {
          x += i % 450;
          y += i ~/ 450;
          n++;
        }
      }
      return n < 50 ? null : ui.Offset(x / n * 2, y / n * 2);
    }

    final start = (await car(0, 0))!;
    expect(start.dx, closeTo(485, 4));
    expect(start.dy, closeTo(540, 6));
    final ahead = (await car(2.4, 0))!;
    expect(ahead.dx, closeTo(485, 4));
    expect(ahead.dy, lessThan(300));
    expect((await car(2.4, 1))!.dx, lessThan(440));
    expect(await car(3.8, 0), isNull);
  });

  test('a missing or broken picture fails before anything is shown', () async {
    final sprites = await testSprites();
    final scene = _scene(sceneTwoSteps);
    for (final broken in [
      {...sprites}..remove('blue'),
      {
        ...sprites,
        'blue': Uint8List.fromList([1, 2, 3]),
      },
    ]) {
      await expectLater(
        PreparedScene.prepare(scene, broken, pixelWidth: 300),
        throwsA(anything),
      );
    }
  });

  group('pack', () {
    late PackSigner signer;
    late Directory dir;

    setUp(() async {
      signer = await PackSigner.create();
      dir = Directory.systemTemp.createTempSync('animations_repo');
    });
    tearDown(() => dir.deleteSync(recursive: true));

    test('schema 5 gives animations in the display language', () async {
      final service = packServiceFor(
        signer,
        await buildAnimatedPack(signer),
        dir: dir,
      );
      final state = await service.load();
      Future<List<QuestionAnimation?>> ticket(AppLanguage lang) async {
        final repo = ContentRepository(state.database!, language: lang);
        final t = (await repo.tickets(LicenceCategory.b)).first;
        return [for (final q in await repo.ticketQuestions(t.id)) q.animation];
      }

      final uz = await ticket(AppLanguage.uzLatin);
      expect(uz[0]!.note, '[SYNTHETIC] izoh');
      expect(uz[0]!.scene.steps, 2);
      expect([uz[1], uz[2]], [null, null]); // none; made for a newer app
      expect(uz[4]!.scene.routes, [SceneRoute.straight, SceneRoute.left]);
      final ru = await ticket(AppLanguage.russian);
      expect(ru[0]!.note, '[SYNTHETIC] пояснение');
      final sprites = await ContentRepository(
        state.database!,
        language: AppLanguage.uzLatin,
      ).animationSprites(['sedan', 'nothing']);
      expect(sprites.keys, ['sedan']);
      await state.database!.close();

      // Opening must not write to the pack, or the next start refuses it.
      final again = await service.load();
      expect(again.isReady, isTrue);
      await again.database!.close();
    });

    test('a schema 4 pack still opens, without animations', () async {
      final service = testPackService(AppConfig.dev(), dir: dir);
      for (var start = 0; start < 2; start++) {
        final state = await service.load();
        expect(state.manifest!.schemaVersion, 4);
        final repo = ContentRepository(
          state.database!,
          language: AppLanguage.uzLatin,
        );
        final t = (await repo.tickets(LicenceCategory.b)).first;
        final questions = await repo.ticketQuestions(t.id);
        expect(questions, hasLength(20));
        expect(questions.every((q) => q.animation == null), isTrue);
        await state.database!.close();
      }
    });
  });
}
