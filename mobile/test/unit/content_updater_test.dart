import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pravago/core/content/content_pack_service.dart';
import 'package:pravago/core/content/content_updater.dart';
import 'package:pravago/core/content/pack_verifier.dart';

import '../helpers/pack_signer.dart';
import '../helpers/pump_app.dart';

/// Content updates from an untrusted server: only genuine, newer packs are
/// kept, they replace the old one at the next start, and nothing else does.
void main() {
  late PackSigner signer;
  late Uint8List sqlite;
  late Directory dir;
  late MemoryPackFloorStore floor;
  late _Server server;
  late ContentPackService service;
  ContentState? open;

  setUpAll(() async {
    signer = await PackSigner.create();
    sqlite = File('assets/content/dev/4.sqlite').readAsBytesSync();
  });

  Future<ContentState> restart() async {
    await open?.database?.close();
    return open = await service.load();
  }

  setUp(() async {
    dir = Directory.systemTemp.createTempSync('updater_test');
    floor = MemoryPackFloorStore();
    server = _Server();
    service = ContentPackService(
      verifier: PackVerifier(
        rootPublicKeys: {PackSigner.rootKeyId: signer.rootPublicKey},
      ),
      channel: 'dev',
      allowSynthetic: true,
      allowUnreviewed: true,
      appVersion: '0.1.0+1',
      floorStore: floor,
      directory: () async => dir,
      bundled: _Bundle(await signer.pack(3, sqlite)),
      clock: () => testNow,
    );
    await restart();
  });
  tearDown(() async {
    await open?.database?.close();
    open = null;
    dir.deleteSync(recursive: true);
  });

  Future<ContentUpdateResult> check({bool allowLarge = false}) =>
      ContentUpdater(server.dio(), service).check(
        currentVersion: open?.manifest?.packVersion ?? 0,
        allowLarge: allowLarge,
      );

  test('a newer pack is staged and used from the next start', () async {
    server.pack = await signer.pack(4, sqlite);
    expect((await check()).outcome, ContentUpdateOutcome.staged);
    expect(open!.manifest!.packVersion, 3);
    // The open database still works while the new pack waits.
    expect(await open!.database!.rows('SELECT 1 FROM questions'), isNotEmpty);

    // A second check does not download it again.
    final downloads = server.downloads;
    expect((await check()).outcome, ContentUpdateOutcome.staged);
    expect(server.downloads, downloads);

    expect((await restart()).manifest!.packVersion, 4);
    expect(await floor.read('dev'), 4);
    expect((await check()).outcome, ContentUpdateOutcome.upToDate);
    // Still there after another start, although the bundle holds v3.
    expect((await restart()).manifest!.packVersion, 4);
    expect(server.query, {
      'channel': 'dev',
      'schema_version': '4',
      'app_version': '0.1.0',
    });
    expect(await service.lastUpdateCheck(), testNow);
  });

  test('same or older version, or none published: nothing happens', () async {
    expect((await check()).outcome, ContentUpdateOutcome.upToDate);
    for (final v in [2, 3]) {
      server.pack = await signer.pack(v, sqlite);
      expect((await check()).outcome, ContentUpdateOutcome.upToDate);
    }
    expect(server.downloads, 0);
  });

  test('a tampered pack is refused and leaves the old one', () async {
    final good = await signer.pack(4, sqlite);
    final bad = Uint8List.fromList(sqlite)..[5000] ^= 1;
    server.pack = RawPack(
      manifest: good.manifest,
      signature: good.signature,
      sqlite: bad,
    );
    final r = await check();
    expect(r.outcome, ContentUpdateOutcome.failed);
    expect(r.rejection, PackRejection.hashMismatch);
    expect((await restart()).manifest!.packVersion, 3);
  });

  test('a pack signed by someone else is refused', () async {
    server.pack = await (await PackSigner.create()).pack(4, sqlite);
    final r = await check();
    expect(r.rejection, PackRejection.badCertificate);
    expect(await service.stagedVersion(), isNull);
  });

  test('staged files changed on disk are not installed', () async {
    server.pack = await signer.pack(4, sqlite);
    await check();
    final f = File('${dir.path}/staged/pack.sqlite');
    f.writeAsBytesSync(f.readAsBytesSync()..[5000] ^= 1);
    expect((await restart()).manifest!.packVersion, 3);
  });

  test('a body longer than announced is cut off', () async {
    server
      ..pack = await signer.pack(4, sqlite)
      ..extra = 1024 * 1024;
    expect((await check()).outcome, ContentUpdateOutcome.failed);
    expect(await service.stagedVersion(), isNull);
  });

  test('large packs need a yes, huge ones are never fetched', () async {
    server.pack = await signer.pack(
      4,
      Uint8List(ContentUpdater.silentLimitBytes + 1),
    );
    final r = await check();
    expect(r.outcome, ContentUpdateOutcome.needsConfirmation);
    expect(r.sizeBytes, ContentUpdater.silentLimitBytes + 1);
    expect(server.downloads, 0);
    expect(
      (await check(allowLarge: true)).outcome,
      ContentUpdateOutcome.staged,
    );

    server.pack = await signer.pack(
      5,
      Uint8List(ContentUpdater.hardLimitBytes + 1),
    );
    expect(
      (await check(allowLarge: true)).outcome,
      ContentUpdateOutcome.failed,
    );
    expect(server.downloads, 1);
  });

  test('offline is reported and changes nothing', () async {
    server.offline = true;
    expect((await check()).outcome, ContentUpdateOutcome.offline);
    expect(await service.lastUpdateCheck(), isNull);
    expect((await restart()).isReady, isTrue);
  });

  test('a broken answer is a failure, not a crash', () async {
    server.garbage = true;
    expect((await check()).outcome, ContentUpdateOutcome.failed);
  });

  test(
    'a revoked pack stops at the next start; old lists are ignored',
    () async {
      server
        ..pack = await signer.pack(4, sqlite)
        ..revocations = await signer.revocations(2, packs: [3]);
      await check();
      // v3 is revoked and v4 takes over.
      expect((await restart()).manifest!.packVersion, 4);

      server.revocations = await signer.revocations(3, packs: [3, 4]);
      await check();
      final state = await restart();
      expect(state.isReady, isFalse);
      expect(state.rejection, PackRejection.packRevoked);

      // Replaying the shorter list does not bring v4 back.
      expect(
        await service.storeRevocations(await signer.revocations(2, packs: [3])),
        isFalse,
      );
      expect((await restart()).isReady, isFalse);

      // A forged list is ignored too.
      expect(
        await service.storeRevocations(
          await (await PackSigner.create()).revocations(9),
        ),
        isFalse,
      );
    },
  );
}

class _Bundle implements BundledPackSource {
  _Bundle(this.pack);
  final RawPack pack;

  @override
  Future<RawPack?> load() async => pack;
}

/// The three public pack endpoints of the backend.
class _Server implements HttpClientAdapter {
  RawPack? pack;
  String? revocations;
  int extra = 0;
  bool offline = false;
  bool garbage = false;
  int downloads = 0;
  Map<String, String>? query;

  Dio dio() =>
      Dio(BaseOptions(baseUrl: 'https://api.test/api/v1/'))
        ..httpClientAdapter = this;

  static ResponseBody _json(int status, Object? body) =>
      ResponseBody.fromString(
        jsonEncode(body),
        status,
        headers: {
          Headers.contentTypeHeader: [Headers.jsonContentType],
        },
      );

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<List<int>>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    if (offline) throw const SocketException('offline');
    if (garbage) return _json(200, ['?']);
    final path = options.uri.path.replaceFirst('/api/v1/content/packs/', '');
    if (path == 'revocations') {
      return revocations == null
          ? _json(404, {'code': 'not_found'})
          : _json(200, {'revocation_list': revocations});
    }
    final p = pack;
    if (p == null) return _json(404, {'code': 'not_found'});
    final manifest = utf8.decode(p.manifest);
    if (path == 'latest') {
      query = options.uri.queryParameters;
      return _json(200, {'manifest': manifest, 'signature': p.signature});
    }
    final version = (jsonDecode(manifest) as Map)['pack_version'];
    expect(path, 'dev/$version/file');
    downloads++;
    return ResponseBody(
      Stream.fromIterable([p.sqlite, if (extra > 0) Uint8List(extra)]),
      200,
    );
  }

  @override
  void close({bool force = false}) {}
}
