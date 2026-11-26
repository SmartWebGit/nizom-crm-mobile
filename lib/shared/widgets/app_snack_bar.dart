import 'package:flutter/material.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_toast.dart';

/// The older way to show a message, kept so call sites stay short: read the messenger before an
/// `await` (`final messenger = ScaffoldMessenger.of(context)`), then
/// `messenger.showSuccess(l10n.journalSaved)` or `messenger.showError(errorMessage(l10n, e))`.
///
/// It shows the app's toast ([AppToast]: above the finger, gone after 2 s); the messenger is only
/// the fallback when no toast host is running (widget tests).
extension AppSnackBar on ScaffoldMessengerState {
  void showSuccess(String message) =>
      AppToast.show(message, kind: AppToastKind.success, messenger: this);

  void showError(String message) =>
      AppToast.show(message, kind: AppToastKind.error, messenger: this);

  void showWarning(String message) =>
      AppToast.show(message, kind: AppToastKind.warning, messenger: this);

  void showInfo(String message) =>
      AppToast.show(message, kind: AppToastKind.info, messenger: this);
}
