import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/auth/auth_controller.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/network/api_exception.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/auth/presentation/auth_layout.dart';
import 'package:nizom_crm_mobile/features/auth/presentation/widgets/auth_background.dart';
import 'package:nizom_crm_mobile/features/auth/presentation/widgets/auth_brand_header.dart';
import 'package:nizom_crm_mobile/features/auth/presentation/widgets/otp_code_field.dart';
import 'package:nizom_crm_mobile/features/parent/presentation/widgets/parent_code_step.dart';
import 'package:nizom_crm_mobile/features/parent/presentation/widgets/parent_phone_step.dart';
import 'package:nizom_crm_mobile/shared/forms/form_feedback.dart';
import 'package:nizom_crm_mobile/shared/forms/validate_form.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_back_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_card.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_step_switcher.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_text_field.dart';

/// SMS-code login for parents (`nizom-docs/api/parent-auth.md`):
/// step 1 sends a 6-digit code to the Tajik phone number; step 2 verifies it and opens the cabinet.
class ParentLoginScreen extends ConsumerStatefulWidget {
  const ParentLoginScreen({super.key});

  @override
  ConsumerState<ParentLoginScreen> createState() => _ParentLoginScreenState();
}

class _ParentLoginScreenState extends ConsumerState<ParentLoginScreen> {
  static const _resendCooldownSeconds = 60;
  static const _otpLength = 6;

  final _phoneFormKey = GlobalKey<FormState>();
  final _codeFormKey = GlobalKey<FormState>();
  final _phoneKey = GlobalKey<AppTextFieldState>();
  final _codeKey = GlobalKey<OtpCodeFieldState>();
  final _phone = TextEditingController();
  final _code = TextEditingController();

  bool _codeSent = false;
  bool _submitting = false;
  int _secondsLeft = 0;
  Timer? _timer;
  Object? _error;

  @override
  void dispose() {
    _timer?.cancel();
    _phone.dispose();
    _code.dispose();
    super.dispose();
  }

  /// Strips non-digits and checks Tajik phone length: 9 digits or 992 + 9 digits.
  String? _validatePhone(String? value) {
    final digits = (value ?? '').replaceAll(RegExp(r'\D'), '');
    final valid =
        digits.length == 9 || (digits.length == 12 && digits.startsWith('992'));
    if (!valid) return context.l10n.parentLoginPhoneInvalid;
    return null;
  }

  String? _validateCode(String? value) {
    final digits = (value ?? '').replaceAll(RegExp(r'\D'), '');
    if (digits.length != _otpLength) return context.l10n.parentLoginCodeInvalid;
    return null;
  }

  void _startCooldown() {
    _timer?.cancel();
    setState(() => _secondsLeft = _resendCooldownSeconds);
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_secondsLeft <= 1) {
        timer.cancel();
        setState(() => _secondsLeft = 0);
      } else {
        setState(() => _secondsLeft--);
      }
    });
  }

  Future<void> _sendCode() async {
    if (_submitting) return;
    final resending = _codeSent;
    if (!resending && !validateForm(_phoneFormKey)) return;

    setState(() {
      _submitting = true;
      _error = null;
    });
    try {
      await ref
          .read(authControllerProvider.notifier)
          .sendParentCode(_phone.text.trim());
      if (!mounted) return;
      if (resending) _code.clear();
      setState(() => _codeSent = true);
      _startCooldown();
    } on Object catch (error) {
      if (!mounted) return;
      setState(() => _error = error);
      if (resending) {
        if (error is ApiException && error.statusCode == 429) {
          _startCooldown();
        }
      } else {
        _phoneKey.currentState?.shake();
      }
      refusedFormFeedback();
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  Future<void> _verifyCode() async {
    if (_submitting) return;
    if (!validateForm(_codeFormKey)) return;

    setState(() {
      _submitting = true;
      _error = null;
    });
    try {
      await ref
          .read(authControllerProvider.notifier)
          .loginParent(phone: _phone.text.trim(), code: _code.text.trim());
      // Success: the router observes the new session and opens the parent home.
    } on Object catch (error) {
      if (!mounted) return;
      if (error is ApiException && error.statusCode == 429) {
        _timer?.cancel();
        _secondsLeft = 0;
      }
      setState(() => _error = error);
      _codeKey.currentState?.shake();
      refusedFormFeedback();
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  void _changePhone() {
    if (_submitting) return;
    _timer?.cancel();
    setState(() {
      _codeSent = false;
      _secondsLeft = 0;
      _error = null;
      _code.clear();
    });
  }

  void _clearError() {
    if (_error != null) setState(() => _error = null);
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.sizeOf(context).height;

    return PopScope(
      canPop: !_codeSent && !_submitting,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && _codeSent && !_submitting) _changePhone();
      },
      child: AuthBackground(
        child: Scaffold(
          backgroundColor: Colors.transparent,
          appBar: AppBar(
            backgroundColor: Colors.transparent,
            elevation: 0,
            leading: const AppBackButton(),
            leadingWidth: AppBackButton.width,
          ),
          body: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.screenH,
                0,
                AppSpacing.screenH,
                AppSpacing.s5,
              ),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: AuthLayout.formMaxWidth,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      SizedBox(
                        height: AuthLayout.logoTopGap(screenHeight) * 0.4,
                      ),
                      const AuthBrandHeader(),
                      const SizedBox(height: AppSpacing.s4),
                      AppCard(
                        child: AppStepSwitcher(
                          stepIndex: _codeSent ? 1 : 0,
                          child: KeyedSubtree(
                            key: ValueKey(_codeSent),
                            child: _codeSent
                                ? ParentCodeStep(
                                    formKey: _codeFormKey,
                                    fieldKey: _codeKey,
                                    controller: _code,
                                    phone: _phone.text.trim(),
                                    secondsLeft: _secondsLeft,
                                    submitting: _submitting,
                                    error: _error,
                                    validator: _validateCode,
                                    onChanged: _clearError,
                                    onResend: _sendCode,
                                    onSubmit: _verifyCode,
                                    onChangePhone: _changePhone,
                                  )
                                : ParentPhoneStep(
                                    formKey: _phoneFormKey,
                                    fieldKey: _phoneKey,
                                    controller: _phone,
                                    submitting: _submitting,
                                    error: _error,
                                    validator: _validatePhone,
                                    onChanged: _clearError,
                                    onSubmit: _sendCode,
                                  ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
