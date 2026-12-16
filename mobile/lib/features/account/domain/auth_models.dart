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

  /// E.164 number of the account (shown on the Profil screen).
  final String phone;

  AuthSession withTokens(String access, String refresh) =>
      AuthSession(accessToken: access, refreshToken: refresh, phone: phone);
}

@immutable
class OtpChallenge {
  const OtpChallenge({
    required this.id,
    required this.expiresIn,
    required this.codeLength,
  });

  final String id;
  final Duration expiresIn;
  final int codeLength;
}

/// Why an account call failed, mapped from the API's problem `code`s.
enum AuthFailure {
  invalidPhone,
  invalidCode,
  rateLimited,
  smsUnavailable,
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

/// Normalizes an Uzbek mobile number to E.164 (`+998XXXXXXXXX`), or null.
String? normalizeUzPhone(String input) {
  final digits = input.replaceAll(RegExp(r'[^0-9]'), '');
  final local = switch (digits.length) {
    9 => digits,
    12 when digits.startsWith('998') => digits.substring(3),
    _ => null,
  };
  return local == null ? null : '+998$local';
}

/// `+998 90 123 45 67` for display.
String formatUzPhone(String e164) {
  if (!RegExp(r'^\+998\d{9}$').hasMatch(e164)) return e164;
  final d = e164.substring(4);
  return '+998 ${d.substring(0, 2)} ${d.substring(2, 5)} '
      '${d.substring(5, 7)} ${d.substring(7)}';
}
