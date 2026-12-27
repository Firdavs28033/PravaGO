import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:dio/dio.dart';
import 'package:pravago/features/account/data/telegram_authenticator.dart';
import 'package:pravago/features/account/domain/auth_models.dart';
import 'package:pravago/features/account/domain/canonical_json.dart';

/// In-memory stand-in for the PravaGO REST API, implementing the same
/// contract as the Django backend for the endpoints the app calls:
/// Telegram sign-in (state + binding verifier), refresh rotation with reuse
/// detection, logout, deletion re-authentication,
/// and outbox sync (idempotent on client_event_id; 409 on a reused id with
/// another payload; per-user cursor). Server-side behaviour itself is
/// tested in backend/apps/*/tests against PostgreSQL.
class FakeApi {
  final Map<String, _User> _users = {};
  final Map<String, _Refresh> _refresh = {};
  final Map<String, String> _access = {}; // token -> phone
  /// state -> pending Telegram login (binding challenge, deletion user).
  final Map<String, _Login> _logins = {};

  /// Codes Telegram issued: code -> (state, phone).
  final Map<String, (String state, String phone)> _codes = {};
  final Map<String, _Event> _events = {};
  int _n = 0;

  /// The number of the Telegram account that confirms logins.
  String telegramPhone = '+998901234567';

  /// Paths requested, in order.
  final List<String> calls = [];

  bool offline = false;
  bool telegramUnavailable = false;

  // AI tutor: what the server would answer next.
  bool aiAvailable = true;
  int aiLimit = 3;
  int aiUsed = 0;

  /// Answer 503 `ai_busy` this many times first.
  int aiBusyTimes = 0;

  /// When set, `POST ai/explanations` / `ai/messages` return it as is.
  (int, Object?)? aiExplanation;
  (int, Object?)? aiMessage;

  /// Bodies and idempotency keys of the AI requests, in order.
  final List<Map<String, Object?>> aiBodies = [];
  final List<String?> aiKeys = [];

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
      case 'POST auth/telegram/start':
        if (telegramUnavailable) return (503, problem('telegram_unavailable'));
        return _startLogin(body!, deletionOf: null);
      case 'POST auth/telegram/complete':
        final login = _consume(body!, deletionOf: null);
        if (login == null) return (401, problem('invalid_credentials'));
        _users.putIfAbsent(login, _User.new);
        return (200, {..._issue(login, _id('fam')), 'phone': login});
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
      case 'POST me/deletion/telegram':
        if (phone == null) return (401, problem('not_authenticated'));
        return _startLogin(body!, deletionOf: phone);
      case 'POST me/deletion':
        if (phone == null) return (401, problem('not_authenticated'));
        final who = _consume(body!, deletionOf: phone);
        if (who != phone) return (401, problem('invalid_credentials'));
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
      case 'GET ai/quota':
        if (phone == null) return (401, problem('not_authenticated'));
        return (200, {..._aiQuota, 'ai_available': aiAvailable});
      case 'POST ai/explanations' || 'POST ai/messages':
        if (phone == null) return (401, problem('not_authenticated'));
        aiBodies.add(body!);
        aiKeys.add(headers['idempotency-key']);
        if (aiBusyTimes > 0) {
          aiBusyTimes--;
          return (503, problem('ai_busy'));
        }
        final reply = path == 'ai/messages' ? aiMessage : aiExplanation;
        if (reply == null) return (404, problem('not_found'));
        final (status, json) = reply;
        if (status != 200) return reply;
        aiUsed++;
        return (200, {...json! as Map<String, Object?>, 'quota': _aiQuota});
    }
    if (method == 'POST' && path.startsWith('ai/explanations/')) {
      if (phone == null) return (401, problem('not_authenticated'));
      aiBodies.add(body!);
      return (204, null);
    }
    return (404, problem('not_found'));
  }

  Map<String, Object?> get _aiQuota => {
    'limit': aiLimit,
    'remaining': aiLimit - aiUsed,
    'resets_at': '2026-12-21T00:00:00+05:00',
  };

  static String _s256(String v) => base64Url
      .encode(sha256.convert(utf8.encode(v)).bytes)
      .replaceAll('=', '');

  (int, Object?) _startLogin(
    Map<String, Object?> body, {
    required String? deletionOf,
  }) {
    final challenge = body['binding_challenge'];
    if (challenge is! String || challenge.length != 43) {
      return (400, {'code': 'validation_error'});
    }
    final state = _id('state');
    _logins[state] = _Login(challenge, deletionOf);
    return (
      201,
      {
        'state': state,
        'authorization_url': 'https://oauth.telegram.org/auth?state=$state',
        'expires_in': 600,
      },
    );
  }

  /// The Telegram account that confirmed [body]'s code, or null.
  String? _consume(Map<String, Object?> body, {required String? deletionOf}) {
    final state = body['state'];
    final login = _logins[state];
    final verifier = body['binding_verifier'];
    if (login == null ||
        login.deletionOf != deletionOf ||
        verifier is! String ||
        _s256(verifier) != login.challenge) {
      return null;
    }
    _logins.remove(state); // single use
    final code = _codes.remove(body['code']);
    if (code == null || code.$1 != state) return null;
    return code.$2;
  }

  /// What Telegram does after the user confirms: a redirect to the app.
  Uri approve(Uri authorizationUrl, {String scheme = 'uz.pravago.app.dev'}) {
    final state = authorizationUrl.queryParameters['state']!;
    final code = _id('code');
    _codes[code] = (state, telegramPhone);
    return Uri.parse('$scheme://telegram-login?code=$code&state=$state');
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

class _Login {
  _Login(this.challenge, this.deletionOf);
  final String challenge;
  final String? deletionOf;
}

/// Plays the Telegram app/page against [FakeApi]: approves, declines (the
/// user taps "Decline") or is closed by the user.
class FakeTelegram implements TelegramAuthenticator {
  FakeTelegram(this.server);

  final FakeApi server;
  bool declines = false;
  bool closes = false;
  int opened = 0;

  @override
  Future<Uri> authenticate(Uri url, {required String callbackScheme}) async {
    opened++;
    if (closes) throw const AuthException(AuthFailure.cancelled);
    final state = url.queryParameters['state']!;
    if (declines) {
      return Uri.parse(
        '$callbackScheme://telegram-login?error=access_denied&state=$state',
      );
    }
    return server.approve(url, scheme: callbackScheme);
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
