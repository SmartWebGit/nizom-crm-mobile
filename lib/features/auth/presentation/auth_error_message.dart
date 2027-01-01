import 'package:nizom_crm_mobile/core/network/api_exception.dart';
import 'package:nizom_crm_mobile/features/auth/domain/auth_error_codes.dart';
import 'package:nizom_crm_mobile/l10n/app_localizations.dart';

/// Where an auth error happened. The same status means different things in different places.
/// Since 2026-12-07 no answer tells whether a login exists (`nizom-docs/changes/
/// 2026-12-07-auth-no-enumeration.md`): an unknown login is a `400` on login and verify-otp and a
/// plain `200` on send-otp, so no text here says "no such user".
enum AuthErrorScope { login, sendCode, verifyCode, resetPassword }

/// The login was refused because of what was typed ("wrong login or password"): sending the same
/// values again cannot help, and each try counts toward the lockout. Other failures (no network, a
/// server error) are not the person's fault and can be retried as they are.
bool isWrongCredentials(Object error) =>
    error is ApiException && error.kind == ApiErrorKind.badRequest;

/// Text for an error of the auth endpoints, chosen by kind and backend `code`. The backend's own
/// `message` is shown only where it explains a refused new password (too short, too common, the
/// same as the login): it comes in the app language, and the backend writes it to reveal nothing.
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
    ApiErrorKind.timeout => l10n.errorTimeout,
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
      ApiErrorKind.tooManyRequests => l10n.authErrorSendCodeTooOften,
      _ => null,
    },
    AuthErrorScope.verifyCode => switch (error.kind) {
      ApiErrorKind.badRequest => l10n.authErrorCodeInvalid,
      ApiErrorKind.tooManyRequests => l10n.authErrorCodeTooManyAttempts,
      _ => null,
    },
    AuthErrorScope.resetPassword => switch (error.kind) {
      ApiErrorKind.badRequest =>
        error.code == AuthErrorCodes.resetTokenInvalid
            ? l10n.authErrorResetSessionExpired
            : _passwordRefusal(l10n, error),
      ApiErrorKind.tooManyRequests => l10n.authErrorTooManyRequests,
      _ => null,
    },
  };
}

/// Why the new password was refused, in the server's words when it gave them.
String _passwordRefusal(AppLocalizations l10n, ApiException error) {
  final reason = error.serverMessage?.trim();
  return reason == null || reason.isEmpty
      ? l10n.authErrorPasswordRejected
      : reason;
}
