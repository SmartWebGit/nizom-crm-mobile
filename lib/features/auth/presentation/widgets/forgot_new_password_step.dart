import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/auth/presentation/auth_error_message.dart';
import 'package:nizom_crm_mobile/features/auth/presentation/auth_validators.dart';
import 'package:nizom_crm_mobile/features/auth/presentation/providers/password_reset_controller.dart';
import 'package:nizom_crm_mobile/features/auth/presentation/widgets/auth_error_text.dart';
import 'package:nizom_crm_mobile/features/auth/presentation/widgets/auth_field_hint.dart';
import 'package:nizom_crm_mobile/features/auth/presentation/widgets/forgot_step_header.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_text_field.dart';

/// Step 3 of "forgot password": the new password, typed twice.
class ForgotNewPasswordStep extends ConsumerStatefulWidget {
  const ForgotNewPasswordStep({super.key, required this.onPasswordChanged});

  /// Called once the backend has accepted the new password; the screen closes and says so.
  final VoidCallback onPasswordChanged;

  @override
  ConsumerState<ForgotNewPasswordStep> createState() =>
      _ForgotNewPasswordStepState();
}

class _ForgotNewPasswordStepState extends ConsumerState<ForgotNewPasswordStep> {
  final _formKey = GlobalKey<FormState>();
  final _password = TextEditingController();
  final _confirmation = TextEditingController();

  @override
  void dispose() {
    _password.dispose();
    _confirmation.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final changed = await ref
        .read(passwordResetControllerProvider.notifier)
        .resetPassword(
          newPassword: _password.text,
          confirmPassword: _confirmation.text,
        );
    if (changed && mounted) widget.onPasswordChanged();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final state = ref.watch(passwordResetControllerProvider);
    final failure = state.failure;

    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ForgotStepHeader(text: l10n.forgotPasswordDescription),
          const SizedBox(height: AppSpacing.s5),
          AppTextField(
            controller: _password,
            labelAbove: true,
            label: l10n.forgotNewPassword,
            hint: l10n.authPasswordPlaceholder,
            prefixIcon: Icons.lock_outline,
            obscure: true,
            enabled: !state.submitting,
            textInputAction: TextInputAction.next,
            autofillHints: const [AutofillHints.newPassword],
            validator: AuthValidators.newPassword(l10n),
          ),
          AuthFieldHint(l10n.forgotPasswordHint),
          const SizedBox(height: AppSpacing.s4),
          AppTextField(
            controller: _confirmation,
            labelAbove: true,
            label: l10n.forgotConfirmPassword,
            hint: l10n.authPasswordPlaceholder,
            prefixIcon: Icons.lock_outline,
            obscure: true,
            enabled: !state.submitting,
            textInputAction: TextInputAction.done,
            autofillHints: const [AutofillHints.newPassword],
            onSubmitted: (_) => _submit(),
            validator: AuthValidators.passwordConfirmation(
              l10n,
              () => _password.text,
            ),
          ),
          if (failure != null) ...[
            const SizedBox(height: AppSpacing.s4),
            AuthErrorText(
              authErrorMessage(l10n, failure.error, failure.scope),
            ),
          ],
          const SizedBox(height: AppSpacing.s5),
          AppButton(
            label: l10n.forgotSave,
            loading: state.submitting,
            onPressed: _submit,
          ),
        ],
      ),
    );
  }
}
