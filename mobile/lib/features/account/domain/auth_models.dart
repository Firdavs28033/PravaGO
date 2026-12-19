import 'package:flutter/foundation.dart';

/// Signed-in session kept in platform secure storage.
@immutable
class AuthSession {
  const AuthSession({
    required this.accessToken,
    required this.refreshToken,
    required this.phone,
  });

  final String accessToken;
  final String refreshToken;

  /// Verified number Telegram shared (shown on the Profil screen), or null
  /// when the user chose not to share it.
  final String? phone;

  AuthSession withTokens(String access, String refresh) =>
      AuthSession(accessToken: access, refreshToken: refresh, phone: phone);
}

/// A started "Log In With Telegram" flow. [bindingVerifier] stays in this
/// app instance: the server finishes the login only for the app that knows
/// it, so another app that catches the redirect cannot use it.
@immutable
class TelegramLogin {
  const TelegramLogin({
    required this.state,
    required this.authorizationUrl,
    required this.bindingVerifier,
  });

  final String state;
  final Uri authorizationUrl;
  final String bindingVerifier;

  /// The authorization code from Telegram's redirect back to the app.
  /// Throws [AuthException] when the redirect is not for this login or
  /// carries an error (for example, the user declined).
  String codeFrom(Uri callback) {
    final q = callback.queryParameters;
    if (q['state'] != state) throw const AuthException(AuthFailure.loginFailed);
    if (q['error'] == 'access_denied') {
      throw const AuthException(AuthFailure.cancelled);
    }
    final code = q['code'];
    if (code == null || code.isEmpty || code.length > 512) {
      throw const AuthException(AuthFailure.loginFailed);
    }
    return code;
  }
}

/// Why an account call failed, mapped from the API's problem `code`s.
enum AuthFailure {
  /// Telegram refused the login, or the confirmation did not match.
  loginFailed,

  /// The user closed Telegram's page or declined.
  cancelled,
  rateLimited,
  telegramUnavailable,
  network,
  signedOut,
  server,
}

class AuthException implements Exception {
  const AuthException(this.failure, {this.retryAfter});

  final AuthFailure failure;
  final Duration? retryAfter;

  @override
  String toString() => 'AuthException($failure)';
}

/// `+998 90 123 45 67` for display.
String formatUzPhone(String e164) {
  if (!RegExp(r'^\+998\d{9}$').hasMatch(e164)) return e164;
  final d = e164.substring(4);
  return '+998 ${d.substring(0, 2)} ${d.substring(2, 5)} '
      '${d.substring(5, 7)} ${d.substring(7)}';
}
