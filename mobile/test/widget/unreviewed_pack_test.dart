import 'dart:io';
import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pravago/app/config/app_config.dart';
import 'package:pravago/app/router/routes.dart';
import 'package:pravago/core/content/content_database.dart';
import 'package:pravago/core/content/content_pack_service.dart';
import 'package:pravago/core/content/pack_verifier.dart';
import 'package:pravago/core/widgets/answer_option.dart';
import 'package:pravago/core/widgets/badges.dart';

import '../helpers/pack_signer.dart';
import '../helpers/pump_app.dart';

/// A preview pack: the questions agree with the traffic rules, but no
/// instructor has reviewed them. The app must say so, and only dev opens it.
/// (Synthetic questions stand in for the real ones here.)
void main() {
  late PackSigner signer;
  late RawPack preview;

  setUpAll(() async {
    signer = await PackSigner.create();
    final dir = Directory.systemTemp.createTempSync('preview_pack');
    addTearDown(() => dir.deleteSync(recursive: true));
    final file = File('${dir.path}/p.sqlite')
      ..writeAsBytesSync(File('assets/content/dev/4.sqlite').readAsBytesSync());
    final db = ContentDatabase(NativeDatabase(file), schemaVersion: 4);
    await db.customStatement(
      "UPDATE questions SET synthetic = 0, review = 'rules_text'",
    );
    await db.close();
    preview = await signer.pack(
      5,
      Uint8List.fromList(file.readAsBytesSync()),
      unreviewed: true,
    );
  });

  ContentPackService service({required bool allowUnreviewed}) {
    final dir = Directory.systemTemp.createTempSync('preview_test');
    addTearDown(() => dir.deleteSync(recursive: true));
    return ContentPackService(
      verifier: PackVerifier(
        rootPublicKeys: {PackSigner.rootKeyId: signer.rootPublicKey},
      ),
      channel: 'dev',
      allowSynthetic: true,
      allowUnreviewed: allowUnreviewed,
      appVersion: kAppVersion,
      floorStore: MemoryPackFloorStore(),
      directory: () async => dir,
      bundled: _Bundle(preview),
      clock: () => testNow,
    );
  }

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 4; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 40)),
      );
      await tester.pump(const Duration(milliseconds: 500));
    }
  }

  Future<void> tap(WidgetTester tester, Finder f) async {
    if (f.evaluate().isEmpty) {
      // Lists build their rows lazily.
      await tester.scrollUntilVisible(
        f,
        150,
        scrollable: find.byType(Scrollable).first,
      );
    }
    await tester.ensureVisible(f);
    await tester.pump();
    await tester.tap(f);
    await settle(tester);
  }

  testWidgets('says that no instructor has checked the questions', (
    tester,
  ) async {
    setScreen(tester);
    await pumpApp(
      tester,
      location: Routes.learn,
      packService: service(allowUnreviewed: true),
    );
    await settle(tester);
    await tap(tester, find.text('Mavzular boʻyicha testlar'));
    expect(find.textContaining('Instruktor hali tekshirmagan'), findsOneWidget);
    await tap(tester, find.text('Chorrahalar'));
    await tap(tester, find.byKey(const ValueKey('topic-length-0')));
    await tap(tester, find.byType(AnswerOption).first);
    await tap(tester, find.byKey(const ValueKey('question-source')));
    expect(find.text('Tekshiruv'), findsOneWidget);
    expect(find.textContaining('Instruktor tekshirmagan'), findsOneWidget);
    expect(find.byType(SyntheticBadge), findsNothing);
  });

  test('is refused where previews are not allowed', () async {
    final state = await service(allowUnreviewed: false).load();
    expect(state.isReady, isFalse);
    expect(state.rejection, PackRejection.unreviewedNotAllowed);
  });
}

class _Bundle implements BundledPackSource {
  const _Bundle(this.pack);

  final RawPack pack;

  @override
  Future<RawPack?> load() async => pack;
}
