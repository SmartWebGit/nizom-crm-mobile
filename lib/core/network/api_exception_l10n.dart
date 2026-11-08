import 'package:nizom_crm_mobile/l10n/app_localizations.dart';

import 'api_exception.dart';

extension ApiExceptionMessage on ApiException {
  /// User-facing text. Like the web, the backend's own message wins when there is one; otherwise
  /// the text is picked by error kind in the user's language.
  String message(AppLocalizations l10n) {
    final server = serverMessage;
    if (server != null &&
        server.isNotEmpty &&
        kind != ApiErrorKind.noConnection) {
      return server;
    }
    return switch (kind) {
      ApiErrorKind.noConnection => l10n.errorNoConnection,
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
