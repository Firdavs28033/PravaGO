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

  /// e.g. `assets/content/dev/2`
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
  final String appVersion;
  final PackFloorStore floorStore;
  final Future<Directory> Function() directory;
  final BundledPackSource? bundled;
  final RevocationList revocations;
  final DateTime Function() _clock;

  static const _sqliteName = 'pack.sqlite';
  static const _manifestName = 'pack.manifest.json';
  static const _sigName = 'pack.sig';

  Future<RawPack?> _installed(Directory dir) async {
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

  Future<PackVerdict> _verify(RawPack p, int floor) => verifier.verify(
    manifestBytes: p.manifest,
    signature: p.signature,
    packBytes: p.sqlite,
    channel: channel,
    allowSynthetic: allowSynthetic,
    appVersion: appVersion,
    highestAcceptedVersion: floor,
    revocations: revocations,
    now: _clock(),
  );

  Future<void> _install(Directory dir, RawPack p) async {
    // Write to temp names, then rename, so a crash never leaves a mix.
    Future<void> put(String name, List<int> bytes) async {
      final tmp = File('${dir.path}/$name.tmp');
      await tmp.writeAsBytes(bytes, flush: true);
      await tmp.rename('${dir.path}/$name');
    }

    await put(_sqliteName, p.sqlite);
    await put(_manifestName, p.manifest);
    await put(_sigName, utf8.encode(p.signature));
  }

  Future<ContentState> load() async {
    final dir = await directory();
    await dir.create(recursive: true);
    final floor = await floorStore.read(channel);

    PackVerdict? installedVerdict;
    final installed = await _installed(dir);
    if (installed != null) installedVerdict = await _verify(installed, floor);

    PackVerdict? bundledVerdict;
    final fromBundle = await bundled?.load();
    if (fromBundle != null) bundledVerdict = await _verify(fromBundle, floor);

    final useBundled =
        bundledVerdict != null &&
        bundledVerdict.accepted &&
        (installedVerdict == null ||
            !installedVerdict.accepted ||
            bundledVerdict.manifest!.packVersion >
                installedVerdict.manifest!.packVersion);

    final PackVerdict verdict;
    if (useBundled) {
      await _install(dir, fromBundle!);
      verdict = bundledVerdict;
    } else if (installedVerdict != null && installedVerdict.accepted) {
      verdict = installedVerdict;
    } else {
      return ContentState.unavailable(
        installedVerdict?.reason ?? bundledVerdict?.reason,
      );
    }

    final manifest = verdict.manifest!;
    if (manifest.packVersion > floor) {
      await floorStore.write(channel, manifest.packVersion);
    }
    final db = ContentDatabase(
      NativeDatabase(File('${dir.path}/$_sqliteName')),
    );
    return ContentState.ready(
      database: db,
      manifest: manifest,
      expired: verdict.expired,
    );
  }
}
