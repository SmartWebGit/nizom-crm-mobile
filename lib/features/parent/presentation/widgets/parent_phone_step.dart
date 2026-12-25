import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/network/api_exception_l10n.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_error_plate.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_reveal.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_text_field.dart';

/// Step 1 of parent SMS login: enter a Tajik phone number to request a 6-digit code.
class ParentPhoneStep extends StatelessWidget {
  const ParentPhoneStep({
    super.key,
    required this.formKey,
    required this.fieldKey,
    required this.controller,
    required this.submitting,
    required this.error,
    required this.validator,
    required this.onChanged,
    required this.onSubmit,
  });

  final GlobalKey<FormState> formKey;
  final GlobalKey<AppTextFieldState> fieldKey;
  final TextEditingController controller;
  final bool submitting;
  final Object? error;
  final FormFieldValidator<String> validator;
  final VoidCallback onChanged;
  final VoidCallback onSubmit;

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
          Text(l10n.parentLoginTitle, style: theme.textTheme.titleMedium),
          const SizedBox(height: AppSpacing.s1),
          Text(
            l10n.parentLoginSubtitle,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: AppSpacing.s4),
          AppTextField(
            key: fieldKey,
            controller: controller,
            label: l10n.parentLoginPhoneLabel,
            hint: '+992 93 123 45 67',
            prefixIcon: LucideIcons.phone,
            enabled: !submitting,
            keyboardType: TextInputType.phone,
            textInputAction: TextInputAction.done,
            autofillHints: const [AutofillHints.telephoneNumber],
            onChanged: (_) => onChanged(),
            onSubmitted: (_) => onSubmit(),
            validator: validator,
          ),
          AppReveal(
            child: err == null
                ? null
                : Padding(
                    padding: const EdgeInsets.only(top: AppSpacing.s3),
                    child: AppErrorPlate(message: errorMessage(l10n, err)),
                  ),
          ),
          const SizedBox(height: AppSpacing.s4),
          AppButton(
            label: l10n.parentLoginSendCode,
            loading: submitting,
            onPressed: onSubmit,
          ),
        ],
      ),
    );
  }
}
