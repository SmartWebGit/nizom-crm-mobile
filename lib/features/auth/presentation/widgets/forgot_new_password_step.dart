import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/auth/domain/password_reset_rules.dart';
import 'package:nizom_crm_mobile/features/auth/presentation/auth_error_message.dart';
import 'package:nizom_crm_mobile/features/auth/presentation/auth_validators.dart';
import 'package:nizom_crm_mobile/features/auth/presentation/providers/password_reset_controller.dart';
import 'package:nizom_crm_mobile/features/auth/presentation/widgets/auth_field_hint.dart';
import 'package:nizom_crm_mobile/features/auth/presentation/widgets/forgot_step_header.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_error_plate.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_reveal.dart';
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
  final _passwordKey = GlobalKey<AppTextFieldState>();
  final _confirmationKey = GlobalKey<AppTextFieldState>();
  final _password = TextEditingController();
  final _confirmation = TextEditingController();
  AutovalidateMode _autovalidateMode = AutovalidateMode.disabled;

  @override
  void dispose() {
    _password.dispose();
    _confirmation.dispose();
    super.dispose();
  }

  void _onPasswordChanged() {
    ref.read(passwordResetControllerProvider.notifier).clearFailure();
    if (_confirmation.text.isNotEmpty &&
        _autovalidateMode == AutovalidateMode.always) {
      _formKey.currentState?.validate();
    }
  }

  void _onConfirmationChanged() {
    ref.read(passwordResetControllerProvider.notifier).clearFailure();
  }

  Future<void> _submit() async {
    final isValid = _formKey.currentState!.validate();
    if (!isValid) {
      setState(() {
        _autovalidateMode = AutovalidateMode.always;
      });
      final newPassIssue = PasswordResetRules.checkNewPassword(_password.text);
      final match = PasswordResetRules.passwordsMatch(
        _password.text,
        _confirmation.text,
      );
      if (newPassIssue != null) _passwordKey.currentState?.shake();
      if (!match) _confirmationKey.currentState?.shake();
      return;
    }

    final changed = await ref
        .read(passwordResetControllerProvider.notifier)
        .resetPassword(
          newPassword: _password.text,
          confirmPassword: _confirmation.text,
        );
    if (changed && mounted) {
      widget.onPasswordChanged();
    } else if (mounted) {
      _passwordKey.currentState?.shake();
      _confirmationKey.currentState?.shake();
    }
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
          ForgotStepHeader(text: l10n.forgotPasswordDescription),
          const SizedBox(height: AppSpacing.s5),
          AppTextField(
            key: _passwordKey,
            controller: _password,
            label: l10n.forgotNewPassword,
            hint: l10n.authPasswordPlaceholder,
            prefixIcon: LucideIcons.lock,
            obscure: true,
            enabled: !state.submitting,
            textInputAction: TextInputAction.next,
            autofillHints: const [AutofillHints.newPassword],
            onChanged: (_) => _onPasswordChanged(),
            validator: AuthValidators.newPassword(l10n),
          ),
          AuthFieldHint(l10n.forgotPasswordHint),
          const SizedBox(height: AppSpacing.s4),
          AppTextField(
            key: _confirmationKey,
            controller: _confirmation,
            label: l10n.forgotConfirmPassword,
            hint: l10n.authPasswordPlaceholder,
            prefixIcon: LucideIcons.lock,
            obscure: true,
            enabled: !state.submitting,
            textInputAction: TextInputAction.done,
            autofillHints: const [AutofillHints.newPassword],
            onChanged: (_) => _onConfirmationChanged(),
            onSubmitted: (_) => _submit(),
            validator: AuthValidators.passwordConfirmation(
              l10n,
              () => _password.text,
            ),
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
            label: l10n.forgotSave,
            loading: state.submitting,
            onPressed: _submit,
          ),
        ],
      ),
    );
  }
}
