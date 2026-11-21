import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/network/api_exception.dart';
import 'package:nizom_crm_mobile/core/subscription/subscription_provider.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/auth/domain/password_reset_rules.dart';
import 'package:nizom_crm_mobile/features/auth/presentation/auth_validators.dart';
import 'package:nizom_crm_mobile/features/profile/data/user_repository.dart';
import 'package:nizom_crm_mobile/l10n/app_localizations.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_text_field.dart';

/// Bottom sheet for `PUT /api/Account/change-password` (matches the web's `ChangePasswordModal`).
class ChangePasswordSheet extends ConsumerStatefulWidget {
  const ChangePasswordSheet({super.key});

  static const int minNewPasswordLength = 8;

  static Future<bool> show(BuildContext context) async {
    final changed = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      // Root navigator: otherwise the sheet opens inside the shell and the floating nav bar covers it.
      useRootNavigator: true,
      builder: (_) => const ChangePasswordSheet(),
    );
    return changed ?? false;
  }

  @override
  ConsumerState<ChangePasswordSheet> createState() =>
      _ChangePasswordSheetState();
}

class _ChangePasswordSheetState extends ConsumerState<ChangePasswordSheet> {
  final _formKey = GlobalKey<FormState>();
  final _oldPassword = TextEditingController();
  final _newPassword = TextEditingController();
  final _confirmPassword = TextEditingController();
  bool _submitting = false;
  Object? _error;

  @override
  void dispose() {
    _oldPassword.dispose();
    _newPassword.dispose();
    _confirmPassword.dispose();
    super.dispose();
  }

  String? _validateOldPassword(AppLocalizations l10n, String? value) {
    final length = (value ?? '').length;
    if (length == 0) return l10n.validationOldPasswordRequired;
    if (length > PasswordResetRules.passwordMaxLength) {
      return l10n.validationPasswordTooLong;
    }
    return null;
  }

  String? _validateNewPassword(AppLocalizations l10n, String? value) {
    final length = (value ?? '').length;
    if (length < ChangePasswordSheet.minNewPasswordLength) {
      return l10n.validationChangePasswordMin;
    }
    if (length > PasswordResetRules.passwordMaxLength) {
      return l10n.validationPasswordTooLong;
    }
    return null;
  }

  /// Any edit takes the previous server error off the screen.
  void _onEdited() => setState(() => _error = null);

  /// All three fields are filled in correctly: otherwise the button stays inactive.
  bool _canSave(AppLocalizations l10n) =>
      _validateOldPassword(l10n, _oldPassword.text) == null &&
      _validateNewPassword(l10n, _newPassword.text) == null &&
      PasswordResetRules.passwordsMatch(
        _newPassword.text,
        _confirmPassword.text,
      );

  String _errorMessage(AppLocalizations l10n, Object error) {
    if (error is! ApiException) return l10n.changePasswordError;
    return switch (error.kind) {
      ApiErrorKind.noConnection => l10n.errorNoConnection,
      ApiErrorKind.tooManyRequests => l10n.errorTooManyRequests,
      ApiErrorKind.server => l10n.errorServer,
      ApiErrorKind.badGateway => l10n.errorBadGateway,
      ApiErrorKind.serviceUnavailable => l10n.errorServiceUnavailable,
      ApiErrorKind.forbidden => l10n.errorForbidden,
      _ => l10n.changePasswordError,
    };
  }

  Future<void> _submit() async {
    if (_submitting ||
        !_canSave(context.l10n) ||
        !_formKey.currentState!.validate()) {
      return;
    }
    setState(() {
      _submitting = true;
      _error = null;
    });
    try {
      await ref
          .read(userRepositoryProvider)
          .changePassword(
            oldPassword: _oldPassword.text,
            newPassword: _newPassword.text,
            confirmPassword: _confirmPassword.text,
          );
      if (mounted) Navigator.of(context).pop(true);
    } catch (error) {
      if (mounted) setState(() => _error = error);
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final isReadOnly = ref.watch(isReadOnlyProvider);
    final error = _error;
    final canSave = _canSave(l10n);
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.only(bottom: bottomInset),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.screenH,
            0,
            AppSpacing.screenH,
            AppSpacing.s4,
          ),
          child: Form(
            key: _formKey,
            // Messages appear while the user types and go away as soon as the value is fixed.
            autovalidateMode: AutovalidateMode.onUserInteraction,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  l10n.profileChangePassword,
                  style: theme.textTheme.titleMedium,
                ),
                const SizedBox(height: AppSpacing.s4),
                AppTextField(
                  controller: _oldPassword,
                  labelAbove: true,
                  label: l10n.changePasswordOld,
                  hint: l10n.authPasswordPlaceholder,
                  prefixIcon: Icons.lock_outline,
                  obscure: true,
                  enabled: !_submitting && !isReadOnly,
                  textInputAction: TextInputAction.next,
                  autofillHints: const [AutofillHints.password],
                  onChanged: (_) => _onEdited(),
                  validator: (value) => _validateOldPassword(l10n, value),
                ),
                const SizedBox(height: AppSpacing.s4),
                AppTextField(
                  controller: _newPassword,
                  labelAbove: true,
                  label: l10n.forgotNewPassword,
                  hint: l10n.authPasswordPlaceholder,
                  prefixIcon: Icons.lock_outline,
                  obscure: true,
                  enabled: !_submitting && !isReadOnly,
                  textInputAction: TextInputAction.next,
                  autofillHints: const [AutofillHints.newPassword],
                  onChanged: (_) => _onEdited(),
                  validator: (value) => _validateNewPassword(l10n, value),
                ),
                const SizedBox(height: AppSpacing.s4),
                AppTextField(
                  controller: _confirmPassword,
                  labelAbove: true,
                  label: l10n.forgotConfirmPassword,
                  hint: l10n.authPasswordPlaceholder,
                  prefixIcon: Icons.lock_outline,
                  obscure: true,
                  enabled: !_submitting && !isReadOnly,
                  textInputAction: TextInputAction.done,
                  autofillHints: const [AutofillHints.newPassword],
                  onChanged: (_) => _onEdited(),
                  onSubmitted: (_) => _submit(),
                  validator: AuthValidators.passwordConfirmation(
                    l10n,
                    () => _newPassword.text,
                  ),
                ),
                if (error != null) ...[
                  const SizedBox(height: AppSpacing.s3),
                  Text(
                    _errorMessage(l10n, error),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.error,
                    ),
                  ),
                ],
                const SizedBox(height: AppSpacing.s5),
                AppButton(
                  label: l10n.forgotSave,
                  loading: _submitting,
                  onPressed: (isReadOnly || !canSave) ? null : _submit,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
