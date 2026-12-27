import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:dio/dio.dart';

import '../../../app/config/app_config.dart';
import '../domain/auth_models.dart';
import 'token_store.dart';

/// REST client for `/auth/*`, `/me*` and authenticated calls in general.
///
/// Access tokens live 15 minutes; on a 401 the client rotates the refresh
/// token once (one refresh at a time, shared by concurrent callers) and
/// retries. If the refresh token is refused the session is cleared: the
/// server revokes the whole token family when a rotated token is reused.
class AccountApi {
  AccountApi(this._dio, this._store, {required this.platform});

  final Dio _dio;
  final TokenStore _store;

  /// `android` or `ios` (sent with sign-in so tokens bind to a device).
  final String platform;

  Future<AuthSession?>? _refreshing;

  static final _options = Options(
    validateStatus: (_) => true,
    responseType: ResponseType.json,
    contentType: Headers.jsonContentType,
  );

  Map<String, Object?> get _device => {
    'platform': platform,
    'app_version': kAppVersion.split('+').first,
  };

  Future<Response<Object?>> _send(
    String method,
    String path, {
    Object? data,
    Map<String, Object?>? query,
    Map<String, String>? headers,
    String? bearer,
    Duration? receiveTimeout,
  }) async {
    try {
      return await _dio.request<Object?>(
        path,
        data: data,
        queryParameters: query,
        options: _options.copyWith(
          method: method,
          receiveTimeout: receiveTimeout,
          headers: {
            ...?headers,
            if (bearer != null) 'Authorization': 'Bearer $bearer',
          },
        ),
      );
    } on DioException {
      throw const AuthException(AuthFailure.network);
    }
  }

  static AuthException _failure(Response<Object?> r) {
    final body = r.data;
    final code = body is Map ? body['code'] : null;
    final retry = int.tryParse(r.headers.value('retry-after') ?? '');
    final failure = switch ((r.statusCode, code)) {
      (429, _) => AuthFailure.rateLimited,
      (503, 'telegram_unavailable') => AuthFailure.telegramUnavailable,
      (400, 'validation_error') => AuthFailure.loginFailed,
      (401, 'invalid_credentials') => AuthFailure.loginFailed,
      (401, _) => AuthFailure.signedOut,
      (403, _) => AuthFailure.signedOut,
      _ => AuthFailure.server,
    };
    return AuthException(
      failure,
      retryAfter: retry == null ? null : Duration(seconds: retry),
    );
  }

  Map<String, Object?> _json(Response<Object?> r) {
    final body = r.data;
    if (body is Map<String, Object?>) return body;
    throw const AuthException(AuthFailure.server);
  }

  /// 32 random bytes, base64url without padding (43 characters).
  static String _newBindingVerifier() {
    final rnd = Random.secure();
    final bytes = List<int>.generate(32, (_) => rnd.nextInt(256));
    return _b64url(bytes);
  }

  static String _b64url(List<int> bytes) =>
      base64Url.encode(bytes).replaceAll('=', '');

  static TelegramLogin _started(Response<Object?> r, String verifier) {
    final b = r.data;
    if (r.statusCode != 201 || b is! Map) throw _failure(r);
    final url = Uri.tryParse(b['authorization_url'] as String? ?? '');
    final state = b['state'] as String?;
    if (url == null || state == null) {
      throw const AuthException(AuthFailure.server);
    }
    return TelegramLogin(
      state: state,
      authorizationUrl: url,
      bindingVerifier: verifier,
    );
  }

  Map<String, Object?> _binding(String verifier) => {
    'binding_challenge': _b64url(sha256.convert(utf8.encode(verifier)).bytes),
  };

  /// Starts "Log In With Telegram"; open [TelegramLogin.authorizationUrl].
  Future<TelegramLogin> startTelegramLogin() async {
    final verifier = _newBindingVerifier();
    final r = await _send(
      'POST',
      'auth/telegram/start',
      data: _binding(verifier),
    );
    return _started(r, verifier);
  }

  /// Finishes the login with Telegram's redirect and stores the session.
  Future<AuthSession> completeTelegramLogin(
    TelegramLogin login,
    Uri callback, {
    required String lang,
  }) async {
    final code = login.codeFrom(callback);
    final r = await _send(
      'POST',
      'auth/telegram/complete',
      data: {
        'state': login.state,
        'code': code,
        'binding_verifier': login.bindingVerifier,
        'device': _device,
        'lang': lang,
      },
    );
    if (r.statusCode != 200) throw _failure(r);
    final b = _json(r);
    final session = AuthSession(
      accessToken: b['access_token']! as String,
      refreshToken: b['refresh_token']! as String,
      phone: b['phone'] as String?,
    );
    await _store.write(session);
    return session;
  }

  Future<AuthSession?> _refresh(AuthSession current) {
    return _refreshing ??= () async {
      try {
        final r = await _send(
          'POST',
          'auth/token/refresh',
          data: {'refresh_token': current.refreshToken},
        );
        if (r.statusCode == 200) {
          final b = _json(r);
          final next = current.withTokens(
            b['access_token']! as String,
            b['refresh_token']! as String,
          );
          await _store.write(next);
          return next;
        }
        if (r.statusCode == 401) {
          await _store.clear(); // revoked, expired or reused: sign out
          return null;
        }
        throw _failure(r);
      } finally {
        _refreshing = null;
      }
    }();
  }

  /// Sends an authenticated request; refreshes the access token once on 401.
  Future<Response<Object?>> authed(
    String method,
    String path, {
    Object? data,
    Map<String, Object?>? query,
    Map<String, String>? headers,
    Duration? receiveTimeout,
  }) async {
    var session = await _store.read();
    if (session == null) throw const AuthException(AuthFailure.signedOut);
    var r = await _send(
      method,
      path,
      data: data,
      query: query,
      headers: headers,
      bearer: session.accessToken,
      receiveTimeout: receiveTimeout,
    );
    if (_tokenRejected(r)) {
      session = await _refresh(session);
      if (session == null) throw const AuthException(AuthFailure.signedOut);
      r = await _send(
        method,
        path,
        data: data,
        query: query,
        headers: headers,
        bearer: session.accessToken,
        receiveTimeout: receiveTimeout,
      );
      if (_tokenRejected(r)) {
        await _store.clear();
        throw const AuthException(AuthFailure.signedOut);
      }
    }
    return r;
  }

  /// 401 because of the access token (not, e.g., a refused Telegram code).
  static bool _tokenRejected(Response<Object?> r) {
    final body = r.data;
    return r.statusCode == 401 &&
        (body is! Map || body['code'] == 'not_authenticated');
  }

  /// Revokes this device's tokens on the server (best effort) and forgets
  /// the session locally either way.
  Future<void> signOut() async {
    try {
      await authed('POST', 'auth/logout');
    } on AuthException {
      // Offline or already revoked: the local session is cleared below.
    } finally {
      await _store.clear();
    }
  }

  /// Starts a Telegram confirmation of account deletion.
  Future<TelegramLogin> startDeletionReauth() async {
    final verifier = _newBindingVerifier();
    final r = await authed(
      'POST',
      'me/deletion/telegram',
      data: _binding(verifier),
    );
    return _started(r, verifier);
  }

  /// Schedules deletion (7-day grace); the server signs out every device.
  Future<DateTime?> confirmDeletion(TelegramLogin login, Uri callback) async {
    final code = login.codeFrom(callback);
    final r = await authed(
      'POST',
      'me/deletion',
      data: {
        'state': login.state,
        'code': code,
        'binding_verifier': login.bindingVerifier,
      },
    );
    if (r.statusCode != 202) throw _failure(r);
    await _store.clear();
    final due = _json(r)['deletion_scheduled_for'] as String?;
    return due == null ? null : DateTime.parse(due);
  }
}
