import 'package:nizom_crm_mobile/core/network/api_exception.dart';
import 'package:nizom_crm_mobile/features/auth/domain/auth_error_codes.dart';
import 'package:nizom_crm_mobile/l10n/app_localizations.dart';

/// Where an auth error happened. The same status means different things in different places:
/// a `404` on login is "wrong login or password", on send-otp it is "no such user".
enum AuthErrorScope { login, sendCode, verifyCode, resetPassword }

/// The login was refused because of what was typed ("wrong login or password"): sending the same
/// values again cannot help, and each try counts toward the lockout. Other failures (no network, a
/// server error) are not the person's fault and can be retried as they are.
bool isWrongCredentials(Object error) =>
    error is ApiException &&
    (error.kind == ApiErrorKind.badRequest ||
        error.kind == ApiErrorKind.notFound);

/// Text for an error of the auth endpoints, chosen by kind and backend `code`, never by the
/// backend's own `message` (it is Tajik only, and it must not reveal more than we mean to).
///
/// The backend gives no `code` to the cooldown, OTP-attempts and IP-limit `429`s, so inside one
/// [scope] they share one text. A code for each would let the app be exact (see the open
/// questions in the task report).
String authErrorMessage(
  AppLocalizations l10n,
  Object error,
  AuthErrorScope scope,
) {
  if (error is! ApiException) return l10n.errorUnknown('—');
  if (error.code == AuthErrorCodes.accountLockedOut) {
    return l10n.authErrorAccountLocked;
  }

  return switch (error.kind) {
    ApiErrorKind.noConnection => l10n.errorNoConnection,
    ApiErrorKind.server => l10n.errorServer,
    ApiErrorKind.badGateway => l10n.errorBadGateway,
    ApiErrorKind.serviceUnavailable => l10n.errorServiceUnavailable,
    ApiErrorKind.forbidden => l10n.authErrorAccountInactive,
    _ =>
      _scopedMessage(l10n, error, scope) ??
          l10n.errorUnknown(error.statusCode?.toString() ?? '—'),
  };
}

String? _scopedMessage(
  AppLocalizations l10n,
  ApiException error,
  AuthErrorScope scope,
) {
  return switch (scope) {
    AuthErrorScope.login =>
      isWrongCredentials(error)
          ? l10n.authLoginError
          : switch (error.kind) {
              ApiErrorKind.tooManyRequests => l10n.authErrorTooManyRequests,
              _ => null,
            },
    AuthErrorScope.sendCode => switch (error.kind) {
      ApiErrorKind.notFound => l10n.authErrorUserNotFound,
      ApiErrorKind.tooManyRequests => l10n.authErrorSendCodeTooOften,
      _ => null,
    },
    AuthErrorScope.verifyCode => switch (error.kind) {
      ApiErrorKind.badRequest => l10n.authErrorCodeInvalid,
      ApiErrorKind.notFound => l10n.authErrorUserNotFound,
      ApiErrorKind.tooManyRequests => l10n.authErrorCodeTooManyAttempts,
      _ => null,
    },
    AuthErrorScope.resetPassword => switch (error.kind) {
      ApiErrorKind.badRequest =>
        error.code == AuthErrorCodes.resetTokenInvalid
            ? l10n.authErrorResetSessionExpired
            : l10n.authErrorPasswordRejected,
      ApiErrorKind.tooManyRequests => l10n.authErrorTooManyRequests,
      _ => null,
    },
  };
}
