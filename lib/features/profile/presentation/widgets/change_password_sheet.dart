import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/network/api_exception_l10n.dart';
import 'package:nizom_crm_mobile/core/subscription/subscription_provider.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/auth/domain/password_reset_rules.dart';
import 'package:nizom_crm_mobile/features/auth/presentation/auth_validators.dart';
import 'package:nizom_crm_mobile/features/auth/presentation/widgets/auth_field_hint.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/providers/profile_account_actions.dart';
import 'package:nizom_crm_mobile/l10n/app_localizations.dart';
import 'package:nizom_crm_mobile/shared/forms/validate_form.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_error_plate.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_sheet.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_sheet_frame.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_text_field.dart';
import 'package:nizom_crm_mobile/shared/widgets/sheet_submit.dart';
import 'package:nizom_crm_mobile/shared/widgets/unsaved_sheet_guard.dart';

/// Bottom sheet for `PUT /api/Account/change-password` (matches the web's `ChangePasswordModal`).
class ChangePasswordSheet extends ConsumerStatefulWidget {
  const ChangePasswordSheet({super.key});

  static Future<bool> show(BuildContext context) async {
    final changed = await showAppSheet<bool>(
      context,
      guarded: true,
      builder: (_) => const ChangePasswordSheet(),
    );
    return changed ?? false;
  }

  @override
  ConsumerState<ChangePasswordSheet> createState() =>
      _ChangePasswordSheetState();
}

class _ChangePasswordSheetState extends ConsumerState<ChangePasswordSheet>
    with SheetSubmit<ChangePasswordSheet> {
  final _formKey = GlobalKey<FormState>();
  final _oldPassword = TextEditingController();
  final _newPassword = TextEditingController();
  final _confirmPassword = TextEditingController();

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
    if (length < PasswordResetRules.newPasswordMinLength) {
      return l10n.validationChangePasswordMin;
    }
    if (length > PasswordResetRules.passwordMaxLength) {
      return l10n.validationPasswordTooLong;
    }
    return null;
  }

  /// All three fields are filled in correctly: otherwise the button stays inactive.
  bool _canSave(AppLocalizations l10n) =>
      _validateOldPassword(l10n, _oldPassword.text) == null &&
      _validateNewPassword(l10n, _newPassword.text) == null &&
      PasswordResetRules.passwordsMatch(
        _newPassword.text,
        _confirmPassword.text,
      );

  Future<void> _submit() async {
    if (!_canSave(context.l10n) || !validateForm(_formKey)) return;
    await submitAndClose(
      () => ref
          .read(profileAccountActionsProvider)
          .changePassword(
            oldPassword: _oldPassword.text,
            newPassword: _newPassword.text,
            confirmPassword: _confirmPassword.text,
          ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isReadOnly = ref.watch(isReadOnlyProvider);
    final error = submitError;
    final canSave = _canSave(l10n);

    return UnsavedSheetGuard(
      values: () => [
        _oldPassword.text,
        _newPassword.text,
        _confirmPassword.text,
      ],
      isBusy: submitting,
      child: AppSheetFrame(
        title: l10n.profileChangePassword,
        subtitle: l10n.changePasswordSubtitle,
        child: Form(
          key: _formKey,
          // Messages appear while the user types and go away as soon as the value is fixed.
          autovalidateMode: AutovalidateMode.onUserInteraction,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppTextField(
                controller: _oldPassword,
                label: l10n.changePasswordOld,
                hint: l10n.authPasswordPlaceholder,
                prefixIcon: LucideIcons.lock,
                obscure: true,
                enabled: !submitting && !isReadOnly,
                textInputAction: TextInputAction.next,
                autofillHints: const [AutofillHints.password],
                onChanged: (_) => clearSubmitError(),
                validator: (value) => _validateOldPassword(l10n, value),
              ),
              const SizedBox(height: AppSpacing.s4),
              AppTextField(
                controller: _newPassword,
                label: l10n.forgotNewPassword,
                hint: l10n.authPasswordPlaceholder,
                prefixIcon: LucideIcons.lock,
                obscure: true,
                enabled: !submitting && !isReadOnly,
                textInputAction: TextInputAction.next,
                autofillHints: const [AutofillHints.newPassword],
                onChanged: (_) => clearSubmitError(),
                validator: (value) => _validateNewPassword(l10n, value),
              ),
              AuthFieldHint(l10n.passwordPolicyHint),
              const SizedBox(height: AppSpacing.s4),
              AppTextField(
                controller: _confirmPassword,
                label: l10n.forgotConfirmPassword,
                hint: l10n.authPasswordPlaceholder,
                prefixIcon: LucideIcons.lock,
                obscure: true,
                enabled: !submitting && !isReadOnly,
                textInputAction: TextInputAction.done,
                autofillHints: const [AutofillHints.newPassword],
                onChanged: (_) => clearSubmitError(),
                onSubmitted: (_) => _submit(),
                validator: AuthValidators.passwordConfirmation(
                  l10n,
                  () => _newPassword.text,
                ),
              ),
              if (error != null) ...[
                const SizedBox(height: AppSpacing.s3),
                AppErrorPlate(
                  message: formReasonMessage(
                    l10n,
                    error,
                    fallback: l10n.changePasswordError,
                  ),
                ),
              ],
              const SizedBox(height: AppSpacing.s5),
              AppButton(
                label: l10n.forgotSave,
                loading: submitting,
                onPressed: (isReadOnly || !canSave) ? null : _submit,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
