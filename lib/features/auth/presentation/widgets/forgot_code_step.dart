import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/auth/presentation/auth_error_message.dart';
import 'package:nizom_crm_mobile/features/auth/presentation/auth_validators.dart';
import 'package:nizom_crm_mobile/features/auth/presentation/providers/password_reset_controller.dart';
import 'package:nizom_crm_mobile/features/auth/presentation/widgets/auth_field_hint.dart';
import 'package:nizom_crm_mobile/features/auth/presentation/widgets/forgot_step_header.dart';
import 'package:nizom_crm_mobile/features/auth/presentation/widgets/otp_code_field.dart';
import 'package:nizom_crm_mobile/features/auth/presentation/widgets/resend_code_row.dart';
import 'package:nizom_crm_mobile/shared/forms/form_feedback.dart';
import 'package:nizom_crm_mobile/shared/forms/validate_form.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_error_plate.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_reveal.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_toast.dart';

/// Step 2 of "forgot password": the 6-digit code from the SMS, and a way to ask for another one.
class ForgotCodeStep extends ConsumerStatefulWidget {
  const ForgotCodeStep({super.key});

  @override
  ConsumerState<ForgotCodeStep> createState() => _ForgotCodeStepState();
}

class _ForgotCodeStepState extends ConsumerState<ForgotCodeStep> {
  final _formKey = GlobalKey<FormState>();
  final _codeKey = GlobalKey<OtpCodeFieldState>();
  final _code = TextEditingController();
  AutovalidateMode _autovalidateMode = AutovalidateMode.disabled;

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  PasswordResetController get _controller =>
      ref.read(passwordResetControllerProvider.notifier);

  /// Whether the last request failed. The controller answers `false` also to a second "Done" while
  /// the first request is on its way, and that is not a refusal.
  bool get _refused =>
      ref.read(passwordResetControllerProvider).failure != null;

  void _onChanged() {
    _controller.clearFailure();
  }

  Future<void> _submit() async {
    if (!validateForm(_formKey)) {
      setState(() {
        _autovalidateMode = AutovalidateMode.always;
      });
      return;
    }
    final accepted = await _controller.verifyCode(_code.text);
    if (accepted || !mounted || !_refused) return;
    _codeKey.currentState?.shake();
    refusedFormFeedback();
    // A wrong or burnt code is useless to edit: start from an empty field.
    _code.clear();
  }

  Future<void> _resend() async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final sent = await _controller.resendCode();
    if (!mounted) return;
    if (!sent) {
      if (_refused) refusedFormFeedback();
      return;
    }
    _code.clear();
    messenger.showInfo(l10n.forgotCodeResent);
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
          ForgotStepHeader(text: l10n.forgotCodeSentTo(state.username)),
          const SizedBox(height: AppSpacing.s2),
          ForgotStepHeader(text: l10n.forgotOtpDescription),
          const SizedBox(height: AppSpacing.s5),
          OtpCodeField(
            key: _codeKey,
            controller: _code,
            label: l10n.forgotCodeLabel,
            hint: l10n.forgotCodePlaceholder,
            enabled: !state.submitting,
            onChanged: (_) => _onChanged(),
            validator: AuthValidators.otpCode(l10n),
            onSubmitted: (_) => _submit(),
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
            label: l10n.forgotConfirmCode,
            loading: state.submitting,
            onPressed: _submit,
          ),
          const SizedBox(height: AppSpacing.s2),
          ResendCodeRow(
            secondsLeft: state.resendSeconds,
            busy: state.submitting,
            onResend: _resend,
          ),
          AuthFieldHint(l10n.forgotNoSmsHint, textAlign: TextAlign.center),
          const SizedBox(height: AppSpacing.s2),
          AppButton(
            label: l10n.forgotChangeUsername,
            variant: AppButtonVariant.text,
            size: AppButtonSize.medium,
            onPressed: state.submitting ? null : _controller.back,
          ),
        ],
      ),
    );
  }
}
