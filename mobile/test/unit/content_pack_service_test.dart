import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:pravago/app/config/app_config.dart';
import 'package:pravago/core/content/content_pack_service.dart';
import 'package:pravago/core/content/pack_verifier.dart';

import '../helpers/pump_app.dart';

/// Start-up loading of the signed dev starter pack (Phase 2 acceptance:
/// tampered / rollback / expired / revoked / wrong channel / synthetic).
void main() {
  late Directory dir;
  late MemoryPackFloorStore floor;
  ContentState? last;

  setUp(() {
    dir = Directory.systemTemp.createTempSync('pack_test');
    floor = MemoryPackFloorStore();
  });
  tearDown(() async {
    await last?.database?.close();
    last = null;
    dir.deleteSync(recursive: true);
  });

  Future<ContentState> load(
    AppConfig config, {
    BundledPackSource? bundled,
    RevocationList revocations = RevocationList.empty,
    DateTime? now,
  }) async {
    // Close the previous handle first: one open connection per file.
    await last?.database?.close();
    final state = last = await testPackService(
      config,
      floor: floor,
      dir: dir,
      bundled: bundled,
      revocations: revocations,
      now: now,
    ).load();
    return state;
  }

  test('dev accepts, installs and opens the bundled synthetic pack', () async {
    final state = await load(AppConfig.dev());
    expect(state.isReady, isTrue);
    expect(state.expired, isFalse);
    expect(state.manifest!.containsSynthetic, isTrue);
    expect(state.manifest!.channel, 'dev');
    expect(File('${dir.path}/pack.sqlite').existsSync(), isTrue);
    expect(await floor.read('dev'), state.manifest!.packVersion);
    final n = await state.database!.rows('SELECT count(*) AS n FROM questions');
    expect(n.first.read<int>('n'), greaterThanOrEqualTo(200));
  });

  test('production refuses the synthetic dev pack', () async {
    final state = await load(AppConfig.prod());
    expect(state.isReady, isFalse);
    // No production root key is embedded yet, so the chain fails first.
    expect(state.rejection, PackRejection.badCertificate);
  });

  test('staging refuses the dev pack', () async {
    final state = await load(AppConfig.staging());
    expect(state.isReady, isFalse);
  });

  test('a tampered installed pack is never opened', () async {
    await load(AppConfig.dev());
    final f = File('${dir.path}/pack.sqlite');
    final bytes = f.readAsBytesSync();
    bytes[bytes.length ~/ 2] ^= 0x01;
    f.writeAsBytesSync(bytes);
    final state = await load(AppConfig.dev(), bundled: _NoBundle());
    expect(state.isReady, isFalse);
    expect(state.rejection, PackRejection.hashMismatch);
  });

  test(
    'a tampered installed pack is replaced by the valid bundled one',
    () async {
      await load(AppConfig.dev());
      final f = File('${dir.path}/pack.sqlite');
      final bytes = f.readAsBytesSync();
      bytes[100] ^= 0xFF;
      f.writeAsBytesSync(bytes);
      final state = await load(AppConfig.dev());
      expect(state.isReady, isTrue);
    },
  );

  test('rollback below the stored floor is refused', () async {
    await floor.write('dev', 2);
    final state = await load(AppConfig.dev());
    expect(state.rejection, PackRejection.rollback);
  });

  test('an expired pack stays usable but is flagged', () async {
    final state = await load(AppConfig.dev(), now: DateTime.utc(2028, 1, 1));
    expect(state.isReady, isTrue);
    expect(state.expired, isTrue);
  });

  test('a revoked pack version is refused', () async {
    final state = await load(
      AppConfig.dev(),
      revocations: const RevocationList(revokedPackVersions: {1}),
    );
    expect(state.rejection, PackRejection.packRevoked);
  });

  test('a revoked signing key is refused', () async {
    final state = await load(
      AppConfig.dev(),
      revocations: const RevocationList(revokedKeyIds: {'cpk-dev-1'}),
    );
    expect(state.rejection, PackRejection.keyRevoked);
  });

  test('no bundled and no installed pack means no content', () async {
    final state = await load(AppConfig.dev(), bundled: _NoBundle());
    expect(state.isReady, isFalse);
    expect(state.rejection, isNull);
  });
}

class _NoBundle implements BundledPackSource {
  @override
  Future<RawPack?> load() async => null;
}
