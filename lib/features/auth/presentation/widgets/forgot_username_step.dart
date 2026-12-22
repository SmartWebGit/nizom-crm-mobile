import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/auth/presentation/auth_error_message.dart';
import 'package:nizom_crm_mobile/features/auth/presentation/auth_validators.dart';
import 'package:nizom_crm_mobile/features/auth/presentation/providers/password_reset_controller.dart';
import 'package:nizom_crm_mobile/features/auth/presentation/widgets/forgot_step_header.dart';
import 'package:nizom_crm_mobile/shared/forms/form_feedback.dart';
import 'package:nizom_crm_mobile/shared/forms/validate_form.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_error_plate.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_reveal.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_text_field.dart';

/// Step 1 of "forgot password": who is asking for the code.
class ForgotUsernameStep extends ConsumerStatefulWidget {
  const ForgotUsernameStep({
    super.key,
    required this.initialUsername,
    required this.onBackToLogin,
  });

  /// What was typed on the login screen (or on this step before the person came back to it).
  final String initialUsername;
  final VoidCallback onBackToLogin;

  @override
  ConsumerState<ForgotUsernameStep> createState() => _ForgotUsernameStepState();
}

class _ForgotUsernameStepState extends ConsumerState<ForgotUsernameStep> {
  final _formKey = GlobalKey<FormState>();
  final _usernameKey = GlobalKey<AppTextFieldState>();
  late final TextEditingController _username = TextEditingController(
    text: widget.initialUsername,
  );
  AutovalidateMode _autovalidateMode = AutovalidateMode.disabled;

  @override
  void dispose() {
    _username.dispose();
    super.dispose();
  }

  void _onChanged() {
    ref.read(passwordResetControllerProvider.notifier).clearFailure();
  }

  Future<void> _submit() async {
    if (!validateForm(_formKey)) {
      setState(() {
        _autovalidateMode = AutovalidateMode.always;
      });
      return;
    }
    final ok = await ref
        .read(passwordResetControllerProvider.notifier)
        .sendCode(_username.text);
    if (ok || !mounted) return;
    // No failure: `false` is the answer to a second "Done" while the first one is on its way.
    if (ref.read(passwordResetControllerProvider).failure == null) return;
    _usernameKey.currentState?.shake();
    refusedFormFeedback();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final state = ref.watch(passwordResetControllerProvider);
    final failure = state.failure;

    return Form(
      key: _formKey,
      autovalidateMode: _autovalidateMode,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ForgotStepHeader(text: l10n.forgotUsernameDescription),
          const SizedBox(height: AppSpacing.s5),
          AppTextField(
            key: _usernameKey,
            controller: _username,
            label: l10n.forgotUsernameLabel,
            hint: l10n.forgotUsernamePlaceholder,
            prefixIcon: LucideIcons.user,
            enabled: !state.submitting,
            textInputAction: TextInputAction.done,
            autofillHints: const [AutofillHints.username],
            onChanged: (_) => _onChanged(),
            onSubmitted: (_) => _submit(),
            validator: AuthValidators.username(l10n),
          ),
          AppReveal(
            child: failure == null
                ? null
                : Padding(
                    padding: const EdgeInsets.only(top: AppSpacing.s4),
                    child: AppErrorPlate(
                      message: authErrorMessage(
                        l10n,
                        failure.error,
                        failure.scope,
                      ),
                    ),
                  ),
          ),
          const SizedBox(height: AppSpacing.s5),
          AppButton(
            label: l10n.forgotSendCode,
            loading: state.submitting,
            onPressed: _submit,
          ),
          const SizedBox(height: AppSpacing.s2),
          AppButton(
            label: l10n.forgotBackToLogin,
            variant: AppButtonVariant.text,
            size: AppButtonSize.medium,
            onPressed: state.submitting ? null : widget.onBackToLogin,
          ),
        ],
      ),
    );
  }
}
