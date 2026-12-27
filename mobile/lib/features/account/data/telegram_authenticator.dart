import 'package:flutter/services.dart';
import 'package:flutter_web_auth_2/flutter_web_auth_2.dart';

import '../domain/auth_models.dart';

/// Opens Telegram's login page and returns the redirect back to the app.
abstract interface class TelegramAuthenticator {
  Future<Uri> authenticate(Uri url, {required String callbackScheme});
}

/// Custom Tabs on Android, ASWebAuthenticationSession on iOS. The redirect
/// uses the app's own scheme (its application ID), registered for the
/// callback activity in AndroidManifest.xml.
class WebTelegramAuthenticator implements TelegramAuthenticator {
  const WebTelegramAuthenticator();

  @override
  Future<Uri> authenticate(Uri url, {required String callbackScheme}) async {
    // The development backend's fake provider answers with the redirect
    // itself: there is no Telegram page to open.
    if (url.scheme == callbackScheme) return url;
    if (url.scheme != 'https') {
      throw const AuthException(AuthFailure.loginFailed);
    }
    try {
      final result = await FlutterWebAuth2.authenticate(
        url: url.toString(),
        callbackUrlScheme: callbackScheme,
      );
      return Uri.parse(result);
    } on PlatformException catch (e) {
      throw AuthException(
        e.code == 'CANCELED' ? AuthFailure.cancelled : AuthFailure.network,
      );
    }
  }
}
