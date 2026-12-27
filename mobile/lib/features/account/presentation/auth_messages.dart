import '../../../l10n/gen/app_localizations.dart';
import '../domain/auth_models.dart';

String authFailureText(AppLocalizations l, AuthFailure f) => switch (f) {
  AuthFailure.loginFailed => l.errLoginFailed,
  AuthFailure.cancelled => l.errLoginCancelled,
  AuthFailure.rateLimited => l.errRateLimited,
  AuthFailure.telegramUnavailable => l.errTelegramUnavailable,
  AuthFailure.network => l.errNetwork,
  AuthFailure.signedOut || AuthFailure.server => l.errServer,
};
