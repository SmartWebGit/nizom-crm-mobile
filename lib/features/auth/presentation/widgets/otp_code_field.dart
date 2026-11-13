import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/auth/domain/password_reset_rules.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_field_decoration.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_labeled_field.dart';

/// Field for the 6-digit code from the SMS, label above: digits only, no more than six, centered
/// and spaced out.
/// The one-time-code autofill hint lets the keyboard offer the code straight from the SMS.
///
/// It is built on `appFieldDecoration` and not on `AppTextField`, which has no input formatters;
/// the shared widget is left alone for one screen.
class OtpCodeField extends StatelessWidget {
  const OtpCodeField({
    super.key,
    required this.controller,
    required this.label,
    required this.hint,
    required this.validator,
    this.enabled = true,
    this.onSubmitted,
  });

  final TextEditingController controller;
  final String label;

  /// Placeholder inside the empty field.
  final String hint;
  final FormFieldValidator<String> validator;
  final bool enabled;
  final ValueChanged<String>? onSubmitted;

  @override
  Widget build(BuildContext context) {
    final field = TextFormField(
      controller: controller,
      enabled: enabled,
      keyboardType: TextInputType.number,
      textInputAction: TextInputAction.done,
      textAlign: TextAlign.center,
      autofillHints: const [AutofillHints.oneTimeCode],
      inputFormatters: [
        FilteringTextInputFormatter.digitsOnly,
        LengthLimitingTextInputFormatter(PasswordResetRules.otpLength),
      ],
      style: Theme.of(
        context,
      ).textTheme.titleLarge?.copyWith(letterSpacing: AppSpacing.s2),
      validator: validator,
      onFieldSubmitted: onSubmitted,
      decoration: appFieldDecoration(context, hint: hint, enabled: enabled),
    );
    return AppLabeledField(label: label, enabled: enabled, child: field);
  }
}
