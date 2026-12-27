import 'dart:convert';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../storage/secure_store.dart';
import 'content_database.dart';
import 'pack_verifier.dart';

/// The three files of a signed pack, as raw bytes.
@immutable
class RawPack {
  const RawPack({
    required this.manifest,
    required this.signature,
    required this.sqlite,
  });

  final Uint8List manifest;
  final String signature;
  final Uint8List sqlite;
}

/// Supplies the pack bundled with the app, if this flavour has one.
abstract interface class BundledPackSource {
  Future<RawPack?> load();
}

/// Reads the starter pack from Flutter assets. Only the dev flavour bundles
/// one (`flavors: [dev]` in pubspec.yaml); elsewhere the assets are absent.
class AssetPackSource implements BundledPackSource {
  const AssetPackSource(this.basePath);

  /// e.g. `assets/content/dev/4`
  final String basePath;

  @override
  Future<RawPack?> load() async {
    try {
      final manifest = await rootBundle.load('$basePath.manifest.json');
      final sig = await rootBundle.loadString('$basePath.sig', cache: false);
      final sqlite = await rootBundle.load('$basePath.sqlite');
      return RawPack(
        manifest: manifest.buffer.asUint8List(),
        signature: sig.trim(),
        sqlite: sqlite.buffer.asUint8List(),
      );
    } on FlutterError {
      return null; // not bundled in this flavour
    }
  }
}

/// Highest pack version ever accepted, per channel (rollback protection).
/// Also keeps the highest revocation-list version (under its own name).
/// Kept in platform secure storage so clearing it needs device access.
abstract interface class PackFloorStore {
  Future<int> read(String channel);
  Future<void> write(String channel, int version);
}

class SecurePackFloorStore implements PackFloorStore {
  SecurePackFloorStore(this._store);

  final SecureStore _store;

  static String _key(String channel) => 'content.pack_floor.$channel';

  @override
  Future<int> read(String channel) async =>
      int.tryParse(await _store.read(_key(channel)) ?? '') ?? 0;

  @override
  Future<void> write(String channel, int version) =>
      _store.write(_key(channel), '$version');
}

class MemoryPackFloorStore implements PackFloorStore {
  final Map<String, int> values = {};

  @override
  Future<int> read(String channel) async => values[channel] ?? 0;

  @override
  Future<void> write(String channel, int version) async =>
      values[channel] = version;
}

enum ContentStatus { ready, unavailable }

/// Result of loading content at start-up.
class ContentState {
  ContentState.ready({
    required ContentDatabase this.database,
    required PackManifest this.manifest,
    required this.expired,
  }) : status = ContentStatus.ready,
       rejection = null;

  ContentState.unavailable([this.rejection])
    : status = ContentStatus.unavailable,
      database = null,
      manifest = null,
      expired = false;

  final ContentStatus status;
  final ContentDatabase? database;
  final PackManifest? manifest;

  /// Past `expires_at`: still usable offline, but the UI shows a banner.
  final bool expired;

  /// Why the best candidate was refused, when nothing could be loaded.
  final PackRejection? rejection;

  bool get isReady => status == ContentStatus.ready;
}

/// Finds, verifies, installs and opens the content pack.
///
/// Every launch re-verifies the installed pack (signature, hash, channel,
/// synthetic policy, rollback floor, revocations) before opening it; a pack
/// that fails is never opened.
class ContentPackService {
  ContentPackService({
    required this.verifier,
    required this.channel,
    required this.allowSynthetic,
    required this.allowUnreviewed,
    required this.appVersion,
    required this.floorStore,
    required this.directory,
    this.bundled,
    this.revocations = RevocationList.empty,
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now;

  final PackVerifier verifier;
  final String channel;
  final bool allowSynthetic;
  final bool allowUnreviewed;
  final String appVersion;
  final PackFloorStore floorStore;
  final Future<Directory> Function() directory;
  final BundledPackSource? bundled;

  /// Built-in list; a newer stored one (from the server) replaces it.
  final RevocationList revocations;
  final DateTime Function() _clock;

  static const _sqliteName = 'pack.sqlite';
  static const _manifestName = 'pack.manifest.json';
  static const _sigName = 'pack.sig';

  /// A downloaded pack waits here until the next app start, so the open
  /// database file is never replaced under a running session.
  static const _stagedDir = 'staged';
  static const _revocationsName = 'revocations.txt';
  static const _lastCheckName = 'last_update_check';

  String get _revocationFloorKey => '$channel.revocations';

  Future<RawPack?> _readPack(Directory dir) async {
    final sqlite = File('${dir.path}/$_sqliteName');
    final manifest = File('${dir.path}/$_manifestName');
    final sig = File('${dir.path}/$_sigName');
    if (!await sqlite.exists() ||
        !await manifest.exists() ||
        !await sig.exists()) {
      return null;
    }
    return RawPack(
      manifest: await manifest.readAsBytes(),
      signature: (await sig.readAsString()).trim(),
      sqlite: await sqlite.readAsBytes(),
    );
  }

  Future<RevocationList> _revocations(Directory dir) async {
    final file = File('${dir.path}/$_revocationsName');
    if (!await file.exists()) return revocations;
    final stored = await verifier.parseRevocationList(
      await file.readAsString(),
      channel: channel,
      minListVersion: await floorStore.read(_revocationFloorKey),
    );
    return stored != null && stored.listVersion >= revocations.listVersion
        ? stored
        : revocations;
  }

  /// Stores a revocation list from the server if it is genuine and not older
  /// than the one already accepted. It applies from the next [load].
  Future<bool> storeRevocations(String encoded) async {
    final list = await verifier.parseRevocationList(
      encoded,
      channel: channel,
      minListVersion: await floorStore.read(_revocationFloorKey),
    );
    if (list == null) return false;
    final dir = await directory();
    await dir.create(recursive: true);
    await _put(dir, _revocationsName, utf8.encode(encoded));
    await floorStore.write(_revocationFloorKey, list.listVersion);
    return true;
  }

  /// Verifies a downloaded pack exactly like an installed one and keeps it
  /// for the next [load]. Returns the refusal reason, or null when staged.
  Future<PackRejection?> stage(RawPack pack) async {
    final dir = await directory();
    final verdict = await _verify(
      pack,
      await floorStore.read(channel),
      await _revocations(dir),
    );
    if (!verdict.accepted) return verdict.reason;
    final staged = Directory('${dir.path}/$_stagedDir');
    await staged.create(recursive: true);
    await _install(staged, pack);
    return null;
  }

  /// Version of the pack waiting for the next start, or null.
  Future<int?> stagedVersion() async {
    final dir = await directory();
    final f = File('${dir.path}/$_stagedDir/$_manifestName');
    if (!await f.exists()) return null;
    try {
      return PackManifest(
        jsonDecode(await f.readAsString()) as Map<String, Object?>,
      ).packVersion;
    } on Object {
      return null;
    }
  }

  Future<DateTime?> lastUpdateCheck() async {
    final f = File('${(await directory()).path}/$_lastCheckName');
    return await f.exists() ? DateTime.tryParse(await f.readAsString()) : null;
  }

  Future<void> markUpdateChecked() async {
    final dir = await directory();
    await dir.create(recursive: true);
    await _put(
      dir,
      _lastCheckName,
      utf8.encode(_clock().toUtc().toIso8601String()),
    );
  }

  Future<PackVerdict> _verify(RawPack p, int floor, RevocationList revoked) =>
      verifier.verify(
        manifestBytes: p.manifest,
        signature: p.signature,
        packBytes: p.sqlite,
        channel: channel,
        allowSynthetic: allowSynthetic,
        allowUnreviewed: allowUnreviewed,
        appVersion: appVersion,
        highestAcceptedVersion: floor,
        revocations: revoked,
        now: _clock(),
      );

  static Future<void> _put(Directory dir, String name, List<int> bytes) async {
    final tmp = File('${dir.path}/$name.tmp');
    await tmp.writeAsBytes(bytes, flush: true);
    await tmp.rename('${dir.path}/$name');
  }

  Future<void> _install(Directory dir, RawPack p) async {
    // Temp name + rename per file. A crash in between leaves a mix that
    // fails verification; the staged or bundled copy is then used again.
    await _put(dir, _sqliteName, p.sqlite);
    await _put(dir, _manifestName, p.manifest);
    await _put(dir, _sigName, utf8.encode(p.signature));
  }

  Future<ContentState> load() async {
    final dir = await directory();
    await dir.create(recursive: true);
    final floor = await floorStore.read(channel);

    final revoked = await _revocations(dir);
    final staged = Directory('${dir.path}/$_stagedDir');

    // The newest acceptable pack wins; on a tie the installed one stays.
    PackVerdict? best;
    RawPack? toInstall; // null while the installed pack is the best
    PackRejection? rejection;
    Future<void> consider(RawPack? pack, {required bool installed}) async {
      if (pack == null) return;
      final verdict = await _verify(pack, floor, revoked);
      if (!verdict.accepted) {
        rejection ??= verdict.reason;
      } else if (best == null ||
          verdict.manifest!.packVersion > best!.manifest!.packVersion) {
        best = verdict;
        toInstall = installed ? null : pack;
      }
    }

    await consider(await _readPack(dir), installed: true);
    await consider(await _readPack(staged), installed: false);
    await consider(await bundled?.load(), installed: false);

    final verdict = best;
    if (verdict == null) return ContentState.unavailable(rejection);
    if (toInstall case final pack?) await _install(dir, pack);
    // Installed now, or refused: either way it is not needed any more.
    if (await staged.exists()) await staged.delete(recursive: true);

    final manifest = verdict.manifest!;
    if (manifest.packVersion > floor) {
      await floorStore.write(channel, manifest.packVersion);
    }
    final db = ContentDatabase(
      NativeDatabase(File('${dir.path}/$_sqliteName')),
      schemaVersion: manifest.schemaVersion,
    );
    return ContentState.ready(
      database: db,
      manifest: manifest,
      expired: verdict.expired,
    );
  }
}
