import 'package:flutter/material.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';

/// Outline decoration of the app's form fields: floating label (or none, when [label] is null and
/// the label is printed above the field by `AppLabeledField`), `radiusMd`, field border color,
/// primary border on focus, error color on error.
///
/// Used by [AppSelect]. `AppTextField` still builds the same decoration by hand: moving it here is
/// a separate cleanup, not part of the feature that introduced this helper.
InputDecoration appFieldDecoration(
  BuildContext context, {
  String? label,
  String? hint,
  String? errorText,
  Widget? suffixIcon,
  bool enabled = true,
}) {
  final scheme = Theme.of(context).colorScheme;
  final inputBorder = context.appColors.inputBorder;

  OutlineInputBorder border(Color color, {double width = 1}) =>
      OutlineInputBorder(
        borderRadius: AppRadius.mdBorder,
        borderSide: BorderSide(color: color, width: width),
      );

  return InputDecoration(
    labelText: label,
    hintText: hint,
    errorText: errorText,
    suffixIcon: suffixIcon,
    enabled: enabled,
    contentPadding: const EdgeInsets.symmetric(
      horizontal: AppSpacing.s4,
      vertical: AppSpacing.s4,
    ),
    border: border(inputBorder),
    enabledBorder: border(inputBorder),
    disabledBorder: border(scheme.outlineVariant),
    focusedBorder: border(scheme.primary, width: 2),
    errorBorder: border(scheme.error),
    focusedErrorBorder: border(scheme.error, width: 2),
  );
}
