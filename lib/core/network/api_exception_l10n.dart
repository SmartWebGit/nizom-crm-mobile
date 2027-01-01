import 'package:nizom_crm_mobile/core/network/api_exception.dart';
import 'package:nizom_crm_mobile/l10n/app_localizations.dart';

extension ApiExceptionMessage on ApiException {
  /// User-facing text. Like the web client (`app/lib/client.ts`), a specific backend `code`
  /// with our localized text takes precedence over the backend's Tajik-only raw message.
  /// Next, if the backend returned a raw message, it is used.
  /// Otherwise, fallback to status / kind based error text.
  String message(AppLocalizations l10n) {
    if (kind == ApiErrorKind.noConnection) {
      return l10n.errorNoConnection;
    }
    if (kind == ApiErrorKind.timeout) {
      return l10n.errorTimeout;
    }

    final codeMessage = switch (code) {
      'PAYROLL_LOCKED' => l10n.errorPayrollLocked,
      'PAYROLL_CENTER_REQUIRED' => l10n.errorPayrollCenterRequired,
      'PAYROLL_LINE_NOT_FOUND' => l10n.errorPayrollLineNotFound,
      'MENTOR_NO_CONTRACT' => l10n.errorMentorNoContract,
      'MENTOR_LAST_TEACHER' => l10n.errorMentorLastTeacher,
      'PAST_EDIT_FORBIDDEN' => l10n.errorPastEditForbidden,
      'PAST_EDIT_REASON_REQUIRED' => l10n.errorPastEditReasonRequired,
      'MENTOR_TIME_CONFLICT' => l10n.mentorConflictDescription,
      _ => null,
    };
    if (codeMessage != null) return codeMessage;

    final server = serverMessage;
    if (server != null && server.isNotEmpty) {
      return server;
    }

    return switch (kind) {
      ApiErrorKind.noConnection => l10n.errorNoConnection,
      ApiErrorKind.timeout => l10n.errorTimeout,
      ApiErrorKind.badRequest => l10n.errorBadRequest,
      ApiErrorKind.unauthorized => l10n.errorForbidden,
      ApiErrorKind.subscriptionSuspended => l10n.errorForbidden,
      ApiErrorKind.forbidden => l10n.errorForbidden,
      ApiErrorKind.notFound => l10n.errorNotFound,
      ApiErrorKind.validation => l10n.errorValidation,
      ApiErrorKind.tooManyRequests => l10n.errorTooManyRequests,
      ApiErrorKind.server => l10n.errorServer,
      ApiErrorKind.badGateway => l10n.errorBadGateway,
      ApiErrorKind.serviceUnavailable => l10n.errorServiceUnavailable,
      ApiErrorKind.unknown => l10n.errorUnknown(statusCode?.toString() ?? '—'),
    };
  }
}

/// Text for any error a provider may hold.
String errorMessage(AppLocalizations l10n, Object error) {
  if (error is ApiException) return error.message(l10n);
  return l10n.errorUnknown('—');
}

/// Text for the refusal of a form whose own words ([fallback], e.g. "Could not change the e-mail")
/// say more than the server's raw message: a problem of the connection, the server or the rights
/// gets the common text, anything else (a refused value, an unknown error) gets [fallback].
String formErrorMessage(
  AppLocalizations l10n,
  Object error, {
  required String fallback,
}) {
  if (error is! ApiException) return fallback;
  return switch (error.kind) {
    ApiErrorKind.noConnection => l10n.errorNoConnection,
    ApiErrorKind.timeout => l10n.errorTimeout,
    ApiErrorKind.tooManyRequests => l10n.errorTooManyRequests,
    ApiErrorKind.server => l10n.errorServer,
    ApiErrorKind.badGateway => l10n.errorBadGateway,
    ApiErrorKind.serviceUnavailable => l10n.errorServiceUnavailable,
    ApiErrorKind.forbidden => l10n.errorForbidden,
    _ => fallback,
  };
}

/// Like [formErrorMessage], for a form whose refusal the server explains better than [fallback]
/// can ("the old password is wrong", "too common a password", "locked for 12 minutes"): a `400`,
/// `429`, `403` or `409` with a `message` shows that `message` (a role above one's own, a month already
/// approved). Since 2026-12-06 it comes in the language of
/// the request (`Accept-Language`, `nizom-docs/changes/2026-12-06-localization-messages.md`).
String formReasonMessage(
  AppLocalizations l10n,
  Object error, {
  required String fallback,
}) {
  if (error is ApiException &&
      (error.kind == ApiErrorKind.badRequest ||
          error.kind == ApiErrorKind.tooManyRequests ||
          error.kind == ApiErrorKind.forbidden ||
          error.statusCode == 409)) {
    final reason = error.serverMessage?.trim();
    if (reason != null && reason.isNotEmpty) return reason;
  }
  return formErrorMessage(l10n, error, fallback: fallback);
}
