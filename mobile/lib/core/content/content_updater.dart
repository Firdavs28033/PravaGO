import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import 'content_database.dart';
import 'content_pack_service.dart';
import 'pack_verifier.dart';

enum ContentUpdateOutcome {
  /// The installed (or already staged) pack is the newest one.
  upToDate,

  /// A newer pack was verified and waits for the next app start.
  staged,

  /// A newer pack exists but is large; the learner decides (mobile data).
  needsConfirmation,

  /// The server could not be reached.
  offline,

  /// The server's answer or the pack was refused.
  failed,
}

@immutable
class ContentUpdateResult {
  const ContentUpdateResult(this.outcome, {this.sizeBytes, this.rejection});

  final ContentUpdateOutcome outcome;
  final int? sizeBytes;
  final PackRejection? rejection;
}

/// Downloads newer signed content packs (docs/API_SPECIFICATION.md §2.2).
///
/// The server is not trusted: size limits apply before and during the
/// download, and [ContentPackService.stage] runs the full signature chain,
/// hash, channel, revocation and rollback checks before anything is kept.
class ContentUpdater {
  ContentUpdater(this._dio, this._service);

  final Dio _dio;
  final ContentPackService _service;

  /// Downloaded without asking (the text-only starter budget, FR-OFF-1).
  static const silentLimitBytes = 8 * 1024 * 1024;

  /// Never downloaded, whatever the server says.
  static const hardLimitBytes = 64 * 1024 * 1024;

  Future<ContentUpdateResult> check({
    required int currentVersion,
    required bool allowLarge,
  }) async {
    try {
      await _updateRevocations();
      final result = await _updatePack(currentVersion, allowLarge);
      await _service.markUpdateChecked();
      return result;
    } on DioException catch (e) {
      return ContentUpdateResult(
        e.response == null && e.type != DioExceptionType.cancel
            ? ContentUpdateOutcome.offline
            : ContentUpdateOutcome.failed,
      );
    } on Object {
      return const ContentUpdateResult(ContentUpdateOutcome.failed);
    }
  }

  Options _json() => Options(
    responseType: ResponseType.json,
    validateStatus: (s) => s == 200 || s == 404,
  );

  Future<void> _updateRevocations() async {
    final r = await _dio.get<Object?>(
      'content/packs/revocations',
      queryParameters: {'channel': _service.channel},
      options: _json(),
    );
    if (r.statusCode != 200) return; // none published yet
    await _service.storeRevocations(
      (r.data! as Map)['revocation_list']! as String,
    );
  }

  Future<ContentUpdateResult> _updatePack(int current, bool allowLarge) async {
    const upToDate = ContentUpdateResult(ContentUpdateOutcome.upToDate);
    final r = await _dio.get<Object?>(
      'content/packs/latest',
      queryParameters: {
        'channel': _service.channel,
        'schema_version': ContentDatabase.packSchemaVersion,
        'app_version': _service.appVersion.split('+').first,
      },
      options: _json(),
    );
    if (r.statusCode != 200) return upToDate;
    final body = r.data! as Map;
    final manifestBytes = utf8.encode(body['manifest']! as String);
    final json =
        jsonDecode(body['manifest']! as String) as Map<String, Object?>;
    final version = PackManifest(json).packVersion;
    final size = json['size_bytes']! as int;
    if (version <= current) return upToDate;
    if (version <= (await _service.stagedVersion() ?? 0)) {
      return const ContentUpdateResult(ContentUpdateOutcome.staged);
    }
    if (size <= 0 || size > hardLimitBytes) {
      return const ContentUpdateResult(ContentUpdateOutcome.failed);
    }
    if (size > silentLimitBytes && !allowLarge) {
      return ContentUpdateResult(
        ContentUpdateOutcome.needsConfirmation,
        sizeBytes: size,
      );
    }
    final cancel = CancelToken();
    final file = await _dio.get<List<int>>(
      'content/packs/${_service.channel}/$version/file',
      cancelToken: cancel,
      onReceiveProgress: (received, _) {
        if (received > size) cancel.cancel('larger than the manifest says');
      },
      options: Options(
        responseType: ResponseType.bytes,
        headers: {'Accept': '*/*'},
        receiveTimeout: const Duration(minutes: 5),
      ),
    );
    final rejection = await _service.stage(
      RawPack(
        manifest: manifestBytes,
        signature: (body['signature']! as String).trim(),
        sqlite: Uint8List.fromList(file.data!),
      ),
    );
    return rejection == null
        ? ContentUpdateResult(ContentUpdateOutcome.staged, sizeBytes: size)
        : ContentUpdateResult(
            ContentUpdateOutcome.failed,
            rejection: rejection,
          );
  }
}
