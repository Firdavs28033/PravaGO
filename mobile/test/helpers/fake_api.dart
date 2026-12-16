import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:pravago/features/account/domain/canonical_json.dart';

/// In-memory stand-in for the PravaGO REST API, implementing the same
/// contract as the Django backend for the endpoints the app calls:
/// OTP sign-in, refresh rotation with reuse detection, logout, deletion,
/// and outbox sync (idempotent on client_event_id; 409 on a reused id with
/// another payload; per-user cursor). Server-side behaviour itself is
/// tested in backend/apps/*/tests against PostgreSQL.
class FakeApi {
  final Map<String, _User> _users = {};
  final Map<String, _Refresh> _refresh = {};
  final Map<String, String> _access = {}; // token -> phone
  final Map<String, (String phone, String code, bool deletion)> _challenges =
      {};
  final Map<String, _Event> _events = {};
  int _n = 0;

  /// Codes "sent" by SMS, newest last.
  final List<String> sentCodes = [];

  /// Paths requested, in order.
  final List<String> calls = [];

  bool offline = false;
  bool smsUnavailable = false;

  /// Revisions the server knows; events for other revisions are rejected.
  Set<String>? knownRevisions;

  String _id(String p) => '$p-${++_n}';

  /// Makes every current access token expire (forces a refresh).
  void expireAccessTokens() => _access.clear();

  Dio dio() =>
      Dio(BaseOptions(baseUrl: 'https://api.test/api/v1/'))
        ..httpClientAdapter = _Adapter(this);

  int eventCount(String phone) =>
      _events.values.where((e) => e.phone == phone).length;

  (int, Object?) handle(
    String method,
    String path,
    Map<String, Object?> q,
    Map<String, Object?>? body,
    Map<String, String> headers,
  ) {
    calls.add('$method $path');
    final auth = headers['authorization'];
    final phone = auth == null
        ? null
        : _access[auth.replaceFirst('Bearer ', '')];
    Object? problem(String code) => {'code': code};
    switch ('$method $path') {
      case 'POST auth/otp/request':
        if (smsUnavailable) return (503, problem('sms_unavailable'));
        final ph = body!['phone']! as String;
        if (!RegExp(r'^\+998\d{9}$').hasMatch(ph)) {
          return (400, problem('validation_error'));
        }
        final id = _id('ch');
        final code = (100000 + _n).toString();
        _challenges[id] = (ph, code, false);
        sentCodes.add(code);
        return (202, {'challenge_id': id, 'expires_in': 300, 'code_length': 6});
      case 'POST auth/otp/verify':
        final ch = _challenges.remove(body!['challenge_id']);
        if (ch == null || ch.$2 != body['code'] || ch.$1 != body['phone']) {
          return (401, problem('invalid_credentials'));
        }
        _users.putIfAbsent(ch.$1, _User.new);
        return (200, _issue(ch.$1, _id('fam')));
      case 'POST auth/token/refresh':
        final r = _refresh[body!['refresh_token']];
        if (r == null) return (401, problem('invalid_credentials'));
        if (r.used) {
          _refresh.forEach((_, v) {
            if (v.family == r.family) v.used = true;
          });
          return (401, problem('invalid_credentials'));
        }
        r.used = true;
        return (200, _issue(r.phone, r.family));
      case 'POST auth/logout':
        if (phone == null) return (401, problem('not_authenticated'));
        _access.removeWhere((_, v) => v == phone);
        return (204, null);
      case 'POST me/deletion/otp':
        if (phone == null) return (401, problem('not_authenticated'));
        final id = _id('ch');
        final code = (200000 + _n).toString();
        _challenges[id] = (phone, code, true);
        sentCodes.add(code);
        return (202, {'challenge_id': id, 'expires_in': 300, 'code_length': 6});
      case 'POST me/deletion':
        if (phone == null) return (401, problem('not_authenticated'));
        final ch = _challenges[body!['challenge_id']];
        if (ch == null || !ch.$3 || ch.$2 != body['code'] || ch.$1 != phone) {
          return (401, problem('invalid_credentials'));
        }
        _challenges.remove(body['challenge_id']);
        _users[phone]!.pendingDeletion = true;
        _access.removeWhere((_, v) => v == phone);
        return (
          202,
          {
            'status': 'pending_deletion',
            'deletion_scheduled_for': '2026-12-27T10:00:00Z',
          },
        );
      case 'POST sync/events':
        if (phone == null) return (401, problem('not_authenticated'));
        return _ingest(phone, (body!['events']! as List).cast());
      case 'GET sync/state':
        if (phone == null) return (401, problem('not_authenticated'));
        final since = int.parse('${q['since']}');
        final limit = int.parse('${q['limit']}');
        final mine =
            _events.values
                .where((e) => e.phone == phone && e.seq > since)
                .toList()
              ..sort((a, b) => a.seq.compareTo(b.seq));
        final page = mine.take(limit).toList();
        return (
          200,
          {
            'events': [
              for (final e in page)
                {
                  'seq': e.seq,
                  'client_event_id': e.id,
                  'type': e.type,
                  'payload': e.payload,
                  if (e.type == 'attempt') 'server': {'is_correct': true},
                },
            ],
            'next_since': page.isEmpty ? since : page.last.seq,
            'has_more': mine.length > limit,
          },
        );
    }
    return (404, problem('not_found'));
  }

  /// Signs [phone] in directly (test setup) and returns the token pair.
  Map<String, Object?> issueSession(String phone) {
    _users.putIfAbsent(phone, _User.new);
    return _issue(phone, _id('fam'));
  }

  Map<String, Object?> _issue(String phone, String family) {
    final access = _id('acc');
    final refresh = _id('ref');
    _access[access] = phone;
    _refresh[refresh] = _Refresh(phone, family);
    return {
      'access_token': access,
      'refresh_token': refresh,
      'token_type': 'Bearer',
      'expires_in': 900,
      'refresh_expires_at': '2027-01-15T00:00:00Z',
    };
  }

  (int, Object?) _ingest(String phone, List<Map<String, Object?>> events) {
    final user = _users[phone]!;
    final results = <Map<String, Object?>>[];
    var conflict = false;
    for (final e in events) {
      final id = e['client_event_id']! as String;
      final payload = (e['payload']! as Map).cast<String, Object?>();
      final hash = payloadSha256(payload);
      if (e['payload_sha256'] != hash) {
        results.add({
          'client_event_id': id,
          'status': 'rejected',
          'code': 'hash_mismatch',
        });
        continue;
      }
      final existing = _events[id];
      if (existing != null) {
        final same = existing.phone == phone && existing.hash == hash;
        conflict |= !same;
        results.add({
          'client_event_id': id,
          'status': same ? 'duplicate' : 'conflict',
        });
        continue;
      }
      if (e['type'] == 'attempt' &&
          knownRevisions != null &&
          !knownRevisions!.contains(payload['revision_id'])) {
        results.add({
          'client_event_id': id,
          'status': 'rejected',
          'code': 'unknown_revision',
        });
        continue;
      }
      _events[id] = _Event(
        id,
        phone,
        e['type']! as String,
        payload,
        hash,
        ++user.seq,
      );
      results.add({'client_event_id': id, 'status': 'accepted'});
    }
    return (conflict ? 409 : 200, {'results': results});
  }
}

class _User {
  int seq = 0;
  bool pendingDeletion = false;
}

class _Refresh {
  _Refresh(this.phone, this.family);
  final String phone;
  final String family;
  bool used = false;
}

class _Event {
  _Event(this.id, this.phone, this.type, this.payload, this.hash, this.seq);
  final String id;
  final String phone;
  final String type;
  final Map<String, Object?> payload;
  final String hash;
  final int seq;
}

class _Adapter implements HttpClientAdapter {
  _Adapter(this.api);

  final FakeApi api;

  @override
  Future<ResponseBody> fetch(
    RequestOptions o,
    Stream<List<int>>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    if (api.offline) {
      throw DioException.connectionError(
        requestOptions: o,
        reason: 'offline (test)',
      );
    }
    Map<String, Object?>? body;
    if (requestStream != null) {
      final bytes = await requestStream.expand((c) => c).toList();
      if (bytes.isNotEmpty) {
        body = (jsonDecode(utf8.decode(bytes)) as Map).cast<String, Object?>();
      }
    }
    final headers = {
      for (final MapEntry(:key, :value) in o.headers.entries)
        key.toLowerCase(): '$value',
    };
    final (status, resp) = api.handle(
      o.method,
      o.path,
      o.queryParameters,
      body,
      headers,
    );
    return ResponseBody.fromString(
      resp == null ? '' : jsonEncode(resp),
      status,
      headers: {
        Headers.contentTypeHeader: ['application/json'],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}
