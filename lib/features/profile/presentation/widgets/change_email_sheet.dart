import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/network/api_exception.dart';
import 'package:nizom_crm_mobile/core/subscription/subscription_provider.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/profile/data/user_repository.dart';
import 'package:nizom_crm_mobile/l10n/app_localizations.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_text_field.dart';

/// Bottom sheet for `PUT /api/User/change-email` (matches the web's `ChangeMailModal`).
class ChangeEmailSheet extends ConsumerStatefulWidget {
  const ChangeEmailSheet({super.key, this.initialEmail});

  static const int maxEmailLength = 254;
  static final RegExp _emailPattern = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');

  final String? initialEmail;

  static Future<bool> show(BuildContext context, {String? initialEmail}) async {
    final changed = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      // Root navigator: otherwise the sheet opens inside the shell and the floating nav bar covers it.
      useRootNavigator: true,
      builder: (_) => ChangeEmailSheet(initialEmail: initialEmail),
    );
    return changed ?? false;
  }

  @override
  ConsumerState<ChangeEmailSheet> createState() => _ChangeEmailSheetState();
}

class _ChangeEmailSheetState extends ConsumerState<ChangeEmailSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _email;
  bool _submitting = false;
  Object? _error;

  @override
  void initState() {
    super.initState();
    _email = TextEditingController(text: widget.initialEmail ?? '');
  }

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  String? _validateEmail(AppLocalizations l10n, String? value) {
    final trimmed = (value ?? '').trim();
    if (trimmed.isEmpty ||
        trimmed.length > ChangeEmailSheet.maxEmailLength ||
        !ChangeEmailSheet._emailPattern.hasMatch(trimmed)) {
      return l10n.validationEmailInvalid;
    }
    return null;
  }

  String _errorMessage(AppLocalizations l10n, Object error) {
    if (error is! ApiException) return l10n.changeEmailError;
    return switch (error.kind) {
      ApiErrorKind.noConnection => l10n.errorNoConnection,
      ApiErrorKind.tooManyRequests => l10n.errorTooManyRequests,
      ApiErrorKind.server => l10n.errorServer,
      ApiErrorKind.badGateway => l10n.errorBadGateway,
      ApiErrorKind.serviceUnavailable => l10n.errorServiceUnavailable,
      ApiErrorKind.forbidden => l10n.errorForbidden,
      _ => l10n.changeEmailError,
    };
  }

  Future<void> _submit() async {
    if (_submitting || !_formKey.currentState!.validate()) return;
    setState(() {
      _submitting = true;
      _error = null;
    });
    try {
      await ref
          .read(userRepositoryProvider)
          .changeEmail(newEmail: _email.text.trim());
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
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  l10n.profileChangeEmail,
                  style: theme.textTheme.titleMedium,
                ),
                const SizedBox(height: AppSpacing.s4),
                AppTextField(
                  controller: _email,
                  labelAbove: true,
                  label: l10n.changeEmailNew,
                  hint: 'example@gmail.com',
                  prefixIcon: Icons.mail_outline,
                  keyboardType: TextInputType.emailAddress,
                  enabled: !_submitting && !isReadOnly,
                  textInputAction: TextInputAction.done,
                  autofillHints: const [AutofillHints.email],
                  onSubmitted: (_) => _submit(),
                  validator: (value) => _validateEmail(l10n, value),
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
                  onPressed: isReadOnly ? null : _submit,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
