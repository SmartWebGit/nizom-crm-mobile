import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/network/api_exception_l10n.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/shared/forms/form_feedback.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_error_plate.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_sheet.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_sheet_frame.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_text_field.dart';
import 'package:nizom_crm_mobile/shared/widgets/sheet_submit.dart';

/// Asks the reason (the server wants one, up to 500 characters, for the history) and then runs
/// [onSubmit]: unapprove, carry a debt, delete a correction.
class SalaryReasonSheet extends StatefulWidget {
  const SalaryReasonSheet({
    super.key,
    required this.title,
    required this.message,
    required this.submitLabel,
    required this.onSubmit,
    this.danger = false,
  });

  final String title;
  final String message;
  final String submitLabel;
  final bool danger;
  final Future<void> Function(String reason) onSubmit;

  static Future<void> show(
    BuildContext context, {
    required String title,
    required String message,
    required String submitLabel,
    required Future<void> Function(String reason) onSubmit,
    bool danger = false,
  }) => showAppSheet<bool>(
    context,
    builder: (_) => SalaryReasonSheet(
      title: title,
      message: message,
      submitLabel: submitLabel,
      danger: danger,
      onSubmit: onSubmit,
    ),
  );

  @override
  State<SalaryReasonSheet> createState() => _SalaryReasonSheetState();
}

class _SalaryReasonSheetState extends State<SalaryReasonSheet>
    with SheetSubmit<SalaryReasonSheet> {
  final _reason = TextEditingController();
  bool _tried = false;

  @override
  void dispose() {
    _reason.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() => _tried = true);
    final reason = _reason.text.trim();
    if (reason.isEmpty) return invalidFormFeedback();
    await submitAndClose(() => widget.onSubmit(reason));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final error = submitError;
    return AppSheetFrame(
      title: widget.title,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(widget.message, style: theme.textTheme.bodyMedium),
          const SizedBox(height: AppSpacing.s3),
          AppTextField(
            controller: _reason,
            label: l10n.salaryReasonLabel,
            hint: l10n.salaryReasonHint,
            enabled: !submitting,
            minLines: 2,
            maxLines: 4,
            inputFormatters: [LengthLimitingTextInputFormatter(500)],
            hasError: _tried && _reason.text.trim().isEmpty,
            onChanged: (_) {
              clearSubmitError();
              if (_tried) setState(() {});
            },
          ),
          if (_tried && _reason.text.trim().isEmpty)
            Padding(
              padding: const EdgeInsets.only(top: AppSpacing.s1),
              child: Text(
                l10n.salaryReasonMissing,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.error,
                ),
              ),
            ),
          if (error != null) ...[
            const SizedBox(height: AppSpacing.s3),
            AppErrorPlate(
              message: formReasonMessage(
                l10n,
                error,
                fallback: l10n.salaryActionError,
              ),
            ),
          ],
          const SizedBox(height: AppSpacing.s5),
          AppButton(
            label: widget.submitLabel,
            variant: widget.danger
                ? AppButtonVariant.danger
                : AppButtonVariant.primary,
            loading: submitting,
            onPressed: submitting ? null : _submit,
          ),
        ],
      ),
    );
  }
}
