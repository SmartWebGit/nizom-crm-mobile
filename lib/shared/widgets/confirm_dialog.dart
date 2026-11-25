import 'package:flutter/material.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';

import 'app_button.dart';

/// Asks "are you sure?" and returns whether the user confirmed. [danger] paints the confirm
/// button red (delete, sign out). Look (white card, title size, buttons) comes from the theme's
/// `dialogTheme` and [AppButton], so every dialog of the app matches.
Future<bool> showConfirmDialog(
  BuildContext context, {
  required String title,
  String? message,
  required String confirmLabel,
  bool danger = false,
}) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (dialogContext) {
      return AlertDialog(
        title: Text(title),
        content: message == null ? null : Text(message),
        actions: [
          AppButton(
            label: dialogContext.l10n.cancel,
            variant: AppButtonVariant.text,
            size: AppButtonSize.medium,
            expanded: false,
            onPressed: () => Navigator.of(dialogContext).pop(false),
          ),
          AppButton(
            label: confirmLabel,
            variant: danger
                ? AppButtonVariant.danger
                : AppButtonVariant.primary,
            size: AppButtonSize.medium,
            expanded: false,
            onPressed: () => Navigator.of(dialogContext).pop(true),
          ),
        ],
      );
    },
  );
  return result ?? false;
}
