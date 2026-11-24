import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/utils/past_edit.dart';
import 'package:nizom_crm_mobile/l10n/app_localizations.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_text_field.dart';

/// The reason a manager gives for changing the past (an unplanned lesson on a past date, a past
/// lesson cancelled). It goes to the activity log, so the API takes 5 to 500 characters.
///
/// A multiline field with its label above, an example inside and a one-line explanation below.
/// It validates itself inside a `Form` (see [validatePastEditReason]). Send the trimmed text:
/// `controller.text.trim()`.
class PastEditReasonField extends StatelessWidget {
  const PastEditReasonField({
    super.key,
    required this.controller,
    this.onChanged,
    this.autovalidateMode,
    this.enabled = true,
    this.focusNode,
  });

  final TextEditingController controller;
  final ValueChanged<String>? onChanged;
  final AutovalidateMode? autovalidateMode;
  final bool enabled;
  final FocusNode? focusNode;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        AppTextField(
          controller: controller,
          label: l10n.pastEditReasonLabel,
          hint: l10n.pastEditReasonPlaceholder,
          labelAbove: true,
          minLines: 2,
          maxLines: 4,
          keyboardType: TextInputType.multiline,
          textInputAction: TextInputAction.newline,
          enabled: enabled,
          focusNode: focusNode,
          onChanged: onChanged,
          autovalidateMode: autovalidateMode,
          inputFormatters: [
            LengthLimitingTextInputFormatter(pastEditReasonMax),
          ],
          validator: (value) => validatePastEditReason(l10n, value),
        ),
        const SizedBox(height: AppSpacing.s2),
        Text(
          l10n.pastEditReasonHint,
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

/// The reason of a past edit must be [pastEditReasonMin] to [pastEditReasonMax] characters once the
/// spaces around it are cut. The limits are the same constants `PastEditRules` checks.
/// Returns the text to show under the field, or `null` when the reason is fine.
String? validatePastEditReason(AppLocalizations l10n, String? value) {
  final length = value?.trim().length ?? 0;
  if (length < pastEditReasonMin) {
    return l10n.validationMinChars(pastEditReasonMin);
  }
  if (length > pastEditReasonMax) {
    return l10n.validationMaxChars(pastEditReasonMax);
  }
  return null;
}
