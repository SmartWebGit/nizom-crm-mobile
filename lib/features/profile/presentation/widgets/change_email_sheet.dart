import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/network/api_exception_l10n.dart';
import 'package:nizom_crm_mobile/core/subscription/subscription_provider.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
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

/// Bottom sheet for `PUT /api/User/change-email` (matches the web's `ChangeMailModal`).
class ChangeEmailSheet extends ConsumerStatefulWidget {
  const ChangeEmailSheet({super.key, this.initialEmail});

  static const int maxEmailLength = 254;
  static final RegExp _emailPattern = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');

  /// Whether [trimmed] looks like an e-mail address the backend will accept.
  static bool isValidEmail(String trimmed) =>
      trimmed.isNotEmpty &&
      trimmed.length <= maxEmailLength &&
      _emailPattern.hasMatch(trimmed);

  final String? initialEmail;

  static Future<bool> show(BuildContext context, {String? initialEmail}) async {
    final changed = await showAppSheet<bool>(
      context,
      guarded: true,
      builder: (_) => ChangeEmailSheet(initialEmail: initialEmail),
    );
    return changed ?? false;
  }

  @override
  ConsumerState<ChangeEmailSheet> createState() => _ChangeEmailSheetState();
}

class _ChangeEmailSheetState extends ConsumerState<ChangeEmailSheet>
    with SheetSubmit<ChangeEmailSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _email;
  late final String _currentEmail;

  @override
  void initState() {
    super.initState();
    _currentEmail = (widget.initialEmail ?? '').trim();
    _email = TextEditingController(text: _currentEmail);
  }

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  String? _validateEmail(AppLocalizations l10n, String? value) {
    return ChangeEmailSheet.isValidEmail((value ?? '').trim())
        ? null
        : l10n.validationEmailInvalid;
  }

  /// Save is possible only for a valid address that differs from the current one: nothing to save
  /// otherwise, and the button says so by staying inactive.
  bool get _canSave {
    final typed = _email.text.trim();
    return ChangeEmailSheet.isValidEmail(typed) &&
        typed.toLowerCase() != _currentEmail.toLowerCase();
  }

  Future<void> _submit() async {
    if (!_canSave || !validateForm(_formKey)) return;
    await submitAndClose(
      () => ref
          .read(profileAccountActionsProvider)
          .changeEmail(_email.text.trim()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isReadOnly = ref.watch(isReadOnlyProvider);
    final error = submitError;

    return UnsavedSheetGuard(
      values: () => [_email.text],
      isBusy: submitting,
      child: AppSheetFrame(
        title: l10n.profileChangeEmail,
        subtitle: l10n.changeEmailSubtitle,
        child: Form(
          key: _formKey,
          // Messages appear while the user types and go away as soon as the value is fixed.
          autovalidateMode: AutovalidateMode.onUserInteraction,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppTextField(
                controller: _email,
                label: l10n.changeEmailNew,
                hint: 'example@gmail.com',
                prefixIcon: LucideIcons.mail,
                keyboardType: TextInputType.emailAddress,
                enabled: !submitting && !isReadOnly,
                textInputAction: TextInputAction.done,
                autofillHints: const [AutofillHints.email],
                onChanged: (_) => clearSubmitError(),
                onSubmitted: (_) => _submit(),
                validator: (value) => _validateEmail(l10n, value),
              ),
              if (error != null) ...[
                const SizedBox(height: AppSpacing.s3),
                AppErrorPlate(
                  message: formErrorMessage(
                    l10n,
                    error,
                    fallback: l10n.changeEmailError,
                  ),
                ),
              ],
              const SizedBox(height: AppSpacing.s5),
              AppButton(
                label: l10n.forgotSave,
                loading: submitting,
                onPressed: (isReadOnly || !_canSave) ? null : _submit,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
