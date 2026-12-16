import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';

import '../domain/auth_models.dart';
import '../domain/sync_events.dart';
import 'account_api.dart';
import 'sync_store.dart';

@immutable
class SyncReport {
  const SyncReport({
    required this.uploaded,
    required this.downloaded,
    required this.refused,
  });

  /// Events the server accepted (or already had).
  final int uploaded;

  /// New answers, exams and settings from other devices.
  final int downloaded;

  /// Events the server refused (invalid or conflicting); never retried.
  final int refused;
}

/// Push the outbox, then pull everything after the cursor
/// (docs/ARCHITECTURE.md §4.3.3). Safe to repeat after any failure:
/// uploads are idempotent on `client_event_id`, downloads are
/// insert-or-ignore and the cursor only moves after a page is stored.
class SyncService {
  SyncService(this._api, this._store, {DateTime Function()? clock})
    : _clock = clock ?? DateTime.now;

  final AccountApi _api;
  final SyncStore _store;
  final DateTime Function() _clock;

  static const batchSize = 500;

  Future<SyncReport> run() async {
    var uploaded = 0;
    var refused = 0;
    var downloaded = 0;
    // Push.
    while (true) {
      final attempts = await _store.pendingAttempts(batchSize);
      final exams = await _store.pendingExams(batchSize - attempts.length);
      final settings = await _store.pendingSettings(
        batchSize - attempts.length - exams.length,
      );
      final events = [
        ...attempts.map(attemptEvent),
        ...exams.map(examEvent),
        ...settings.map(settingEvent),
      ];
      if (events.isEmpty) break;
      final r = await _api.authed(
        'POST',
        'sync/events',
        data: {'events': events},
        headers: {'Idempotency-Key': const Uuid().v4().replaceAll('-', '')},
      );
      if (r.statusCode != 200 && r.statusCode != 409) {
        throw const AuthException(AuthFailure.server);
      }
      final results = (r.data! as Map)['results'] as List;
      final states = <String, int>{};
      for (final item in results.cast<Map<Object?, Object?>>()) {
        final id = item['client_event_id']! as String;
        switch (item['status']) {
          case 'accepted' || 'duplicate':
            states[id] = SyncState.synced;
            uploaded++;
          default: // conflict or rejected: keep locally, never resend
            states[id] = SyncState.rejected;
            refused++;
        }
      }
      await _store.markResults(states);
      if (states.isEmpty) break; // defensive: never loop on a bad reply
      if (events.length < batchSize) break;
    }
    // Pull.
    var since = await _store.cursor();
    while (true) {
      final r = await _api.authed(
        'GET',
        'sync/state',
        query: {'since': since, 'limit': batchSize},
      );
      if (r.statusCode != 200) throw const AuthException(AuthFailure.server);
      final body = r.data! as Map;
      for (final e in (body['events'] as List).cast<Map<Object?, Object?>>()) {
        final payload = (e['payload']! as Map).cast<String, Object?>();
        final added = switch (e['type']) {
          'attempt' => await _store.insertRemoteAttempt(
            e['client_event_id']! as String,
            payload,
            isCorrect: ((e['server'] as Map?)?['is_correct'] as bool?) ?? false,
          ),
          'exam_session' => await _store.insertRemoteExam(payload),
          'setting' => await _store.applyRemoteSetting(payload),
          _ => false,
        };
        if (added) downloaded++;
      }
      since = body['next_since']! as int;
      await _store.setCursor(since);
      if (body['has_more'] != true) break;
    }
    await _store.setLastSyncAt(_clock());
    return SyncReport(
      uploaded: uploaded,
      downloaded: downloaded,
      refused: refused,
    );
  }
}
