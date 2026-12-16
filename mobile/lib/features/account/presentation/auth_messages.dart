import '../../../l10n/gen/app_localizations.dart';
import '../domain/auth_models.dart';

String authFailureText(AppLocalizations l, AuthFailure f) => switch (f) {
  AuthFailure.invalidPhone => l.errInvalidPhone,
  AuthFailure.invalidCode => l.errInvalidCode,
  AuthFailure.rateLimited => l.errRateLimited,
  AuthFailure.smsUnavailable => l.errSmsUnavailable,
  AuthFailure.network => l.errNetwork,
  AuthFailure.signedOut || AuthFailure.server => l.errServer,
};
