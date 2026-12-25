import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/network/api_exception_l10n.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/auth/presentation/widgets/otp_code_field.dart';
import 'package:nizom_crm_mobile/features/auth/presentation/widgets/resend_code_row.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_error_plate.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_reveal.dart';

/// Step 2 of parent SMS login: enter the 6-digit code from SMS, resend after cooldown, or go back.
class ParentCodeStep extends StatelessWidget {
  const ParentCodeStep({
    super.key,
    required this.formKey,
    required this.fieldKey,
    required this.controller,
    required this.phone,
    required this.secondsLeft,
    required this.submitting,
    required this.error,
    required this.validator,
    required this.onChanged,
    required this.onResend,
    required this.onSubmit,
    required this.onChangePhone,
  });

  final GlobalKey<FormState> formKey;
  final GlobalKey<OtpCodeFieldState> fieldKey;
  final TextEditingController controller;
  final String phone;
  final int secondsLeft;
  final bool submitting;
  final Object? error;
  final FormFieldValidator<String> validator;
  final VoidCallback onChanged;
  final VoidCallback onResend;
  final VoidCallback onSubmit;
  final VoidCallback onChangePhone;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final err = error;

    return Form(
      key: formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.parentLoginCodeTitle, style: theme.textTheme.titleMedium),
          const SizedBox(height: AppSpacing.s1),
          Text(
            l10n.parentLoginCodeSentHint(phone),
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: AppSpacing.s4),
          OtpCodeField(
            key: fieldKey,
            controller: controller,
            label: l10n.parentLoginCodeLabel,
            hint: '000000',
            enabled: !submitting,
            validator: validator,
            onChanged: (_) => onChanged(),
            onSubmitted: (_) => onSubmit(),
          ),
          const SizedBox(height: AppSpacing.s2),
          ResendCodeRow(
            secondsLeft: secondsLeft,
            busy: submitting,
            onResend: onResend,
          ),
          AppReveal(
            child: err == null
                ? null
                : Padding(
                    padding: const EdgeInsets.only(top: AppSpacing.s2),
                    child: AppErrorPlate(message: errorMessage(l10n, err)),
                  ),
          ),
          const SizedBox(height: AppSpacing.s4),
          AppButton(
            label: l10n.authSignIn,
            loading: submitting,
            onPressed: onSubmit,
          ),
          const SizedBox(height: AppSpacing.s2),
          AppButton(
            label: l10n.parentLoginChangePhone,
            variant: AppButtonVariant.text,
            size: AppButtonSize.small,
            onPressed: submitting ? null : onChangePhone,
          ),
        ],
      ),
    );
  }
}
