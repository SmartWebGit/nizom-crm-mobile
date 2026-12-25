import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/auth/auth_controller.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/navigation/app_modules.dart';
import 'package:nizom_crm_mobile/core/network/api_exception.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/auth/domain/auth_error_codes.dart';
import 'package:nizom_crm_mobile/features/auth/presentation/auth_error_message.dart';
import 'package:nizom_crm_mobile/features/auth/presentation/auth_layout.dart';
import 'package:nizom_crm_mobile/features/auth/presentation/auth_validators.dart';
import 'package:nizom_crm_mobile/features/auth/presentation/widgets/auth_background.dart';
import 'package:nizom_crm_mobile/features/auth/presentation/widgets/auth_brand_header.dart';
import 'package:nizom_crm_mobile/features/auth/presentation/widgets/auth_field_hint.dart';
import 'package:nizom_crm_mobile/features/auth/presentation/widgets/login_help_button.dart';
import 'package:nizom_crm_mobile/shared/forms/form_feedback.dart';
import 'package:nizom_crm_mobile/shared/forms/validate_form.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_card.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_error_plate.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_reveal.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_text_field.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _usernameKey = GlobalKey<AppTextFieldState>();
  final _passwordKey = GlobalKey<AppTextFieldState>();
  final _username = TextEditingController();
  final _password = TextEditingController();
  bool _submitting = false;
  AutovalidateMode _autovalidateMode = AutovalidateMode.disabled;

  /// The failed login's error, kept as an object (not as text) so the message is chosen when it
  /// is drawn and follows the app language.
  Object? _error;

  @override
  void dispose() {
    _username.dispose();
    _password.dispose();
    super.dispose();
  }

  void _onFieldChanged() {
    if (_error != null) {
      setState(() => _error = null);
    }
  }

  /// The last try was refused because of the typed login or password. Until one of them is
  /// changed there is nothing to send again.
  bool get _credentialsRejected {
    final error = _error;
    return error != null && isWrongCredentials(error);
  }

  Future<void> _submit() async {
    if (_submitting || _credentialsRejected) return;

    if (!validateForm(_formKey)) {
      setState(() {
        _autovalidateMode = AutovalidateMode.always;
      });
      return;
    }

    setState(() {
      _submitting = true;
      _error = null;
    });
    try {
      await ref
          .read(authControllerProvider.notifier)
          .login(username: _username.text.trim(), password: _password.text);
      // Success: the router sees the new session and leaves this screen by itself.
    } on Object catch (error) {
      if (mounted) {
        setState(() => _error = error);
        _usernameKey.currentState?.shake();
        _passwordKey.currentState?.shake();
        refusedFormFeedback();
      }
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  /// Opens "forgot password" with what is typed so far. When the password is reset, the screen
  /// hands the login back and it is filled in here.
  Future<void> _openForgotPassword() async {
    final typed = _username.text.trim();
    final location = typed.isEmpty
        ? AppRoutes.forgotPassword
        : Uri(
            path: AppRoutes.forgotPassword,
            queryParameters: {'username': typed},
          ).toString();
    final username = await context.push<String>(location);
    if (username == null || !mounted) return;
    setState(() {
      _username.text = username;
      _password.clear();
      _error = null;
      _autovalidateMode = AutovalidateMode.disabled;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final error = _error;
    // After a lockout the way out is a password reset, so the link is highlighted.
    final lockedOut =
        error is ApiException && error.code == AuthErrorCodes.accountLockedOut;
    // Wrong login or password: both fields are marked and the button waits for a change.
    final rejected = _credentialsRejected;
    final screenHeight = MediaQuery.sizeOf(context).height;

    return AuthBackground(
      child: Scaffold(
        // The background paints the screen and stays put when the keyboard opens.
        backgroundColor: Colors.transparent,
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.screenH,
              AppSpacing.s3,
              AppSpacing.screenH,
              AppSpacing.s5,
            ),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: AuthLayout.formMaxWidth,
                ),
                child: Form(
                  key: _formKey,
                  autovalidateMode: _autovalidateMode,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      SizedBox(height: AuthLayout.logoTopGap(screenHeight)),
                      const AuthBrandHeader(),
                      SizedBox(height: AuthLayout.formTopGap(screenHeight)),
                      AppCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            AppTextField(
                              key: _usernameKey,
                              controller: _username,
                              label: l10n.authUsername,
                              hint: l10n.authUsernamePlaceholder,
                              prefixIcon: LucideIcons.user,
                              enabled: !_submitting,
                              hasError: rejected,
                              textInputAction: TextInputAction.next,
                              autofillHints: const [AutofillHints.username],
                              onChanged: (_) => _onFieldChanged(),
                              validator: AuthValidators.username(l10n),
                            ),
                            AuthFieldHint(l10n.authUsernameHint),
                            const SizedBox(height: AppSpacing.s4),
                            AppTextField(
                              key: _passwordKey,
                              controller: _password,
                              label: l10n.authPassword,
                              hint: l10n.authPasswordPlaceholder,
                              prefixIcon: LucideIcons.lock,
                              obscure: true,
                              enabled: !_submitting,
                              hasError: rejected,
                              textInputAction: TextInputAction.done,
                              autofillHints: const [AutofillHints.password],
                              onChanged: (_) => _onFieldChanged(),
                              onSubmitted: (_) => _submit(),
                              validator: AuthValidators.loginPassword(l10n),
                            ),
                            AuthFieldHint(l10n.authPasswordHint),
                            Align(
                              alignment: AlignmentDirectional.centerEnd,
                              child: AppButton(
                                label: l10n.authForgotPassword,
                                variant: lockedOut
                                    ? AppButtonVariant.outline
                                    : AppButtonVariant.text,
                                size: AppButtonSize.small,
                                expanded: false,
                                onPressed: _submitting
                                    ? null
                                    : _openForgotPassword,
                              ),
                            ),
                            AppReveal(
                              child: error == null
                                  ? null
                                  : Padding(
                                      padding: const EdgeInsets.only(
                                        top: AppSpacing.s2,
                                      ),
                                      child: AppErrorPlate(
                                        message: authErrorMessage(
                                          l10n,
                                          error,
                                          AuthErrorScope.login,
                                        ),
                                      ),
                                    ),
                            ),
                            const SizedBox(height: AppSpacing.s4),
                            AppButton(
                              label: l10n.authSignIn,
                              loading: _submitting,
                              onPressed: rejected ? null : _submit,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSpacing.s2),
                      AppButton(
                        label: l10n.parentLoginEntry,
                        variant: AppButtonVariant.text,
                        size: AppButtonSize.small,
                        onPressed: _submitting
                            ? null
                            : () => context.push(AppRoutes.parentLogin),
                      ),
                      LoginHelpButton(enabled: !_submitting),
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
