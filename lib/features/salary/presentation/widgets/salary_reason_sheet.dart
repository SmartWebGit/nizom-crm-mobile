import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/network/api_exception_l10n.dart';
import 'package:nizom_crm_mobile/core/subscription/subscription_provider.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/salary/presentation/widgets/salary_reason_field.dart';
import 'package:nizom_crm_mobile/shared/forms/validate_form.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_error_plate.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_sheet.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_sheet_frame.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_toast.dart';
import 'package:nizom_crm_mobile/shared/widgets/sheet_submit.dart';
import 'package:nizom_crm_mobile/shared/widgets/toast_event.dart';
import 'package:nizom_crm_mobile/shared/widgets/unsaved_sheet_guard.dart';

/// Asks the reason (the server wants one for the history) and then runs [onSubmit]: unapprove,
/// carry a debt, delete a correction, take a line back to the calculated sum.
class SalaryReasonSheet extends ConsumerStatefulWidget {
  const SalaryReasonSheet({
    super.key,
    required this.title,
    required this.message,
    required this.submitLabel,
    required this.done,
    required this.onSubmit,
    this.danger = false,
  });

  final String title;
  final String message;
  final String submitLabel;

  /// Said when it worked.
  final String done;
  final bool danger;
  final Future<void> Function(String reason) onSubmit;

  static Future<void> show(
    BuildContext context, {
    required String title,
    required String message,
    required String submitLabel,
    required String done,
    required Future<void> Function(String reason) onSubmit,
    bool danger = false,
  }) => showAppSheet<bool>(
    context,
    guarded: true,
    builder: (_) => SalaryReasonSheet(
      title: title,
      message: message,
      submitLabel: submitLabel,
      done: done,
      danger: danger,
      onSubmit: onSubmit,
    ),
  );

  @override
  ConsumerState<SalaryReasonSheet> createState() => _SalaryReasonSheetState();
}

class _SalaryReasonSheetState extends ConsumerState<SalaryReasonSheet>
    with SheetSubmit<SalaryReasonSheet> {
  final _formKey = GlobalKey<FormState>();
  final _reason = TextEditingController();

  @override
  void dispose() {
    _reason.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!validateForm(_formKey)) return;
    final messenger = ScaffoldMessenger.of(context);
    await submitAndClose(() async {
      await widget.onSubmit(_reason.text.trim());
      messenger.showSuccess(
        widget.done,
        event: widget.danger ? ToastEvent.removed : ToastEvent.saved,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isReadOnly = ref.watch(isReadOnlyProvider);
    final error = submitError;
    return UnsavedSheetGuard(
      isBusy: submitting,
      values: () => [_reason.text.trim()],
      child: AppSheetFrame(
        title: widget.title,
        child: Form(
          key: _formKey,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                widget.message,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: AppSpacing.s3),
              SalaryReasonField(
                controller: _reason,
                enabled: !submitting && !isReadOnly,
                onChanged: clearSubmitError,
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
                locked: isReadOnly,
                onPressed: submitting ? null : _submit,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
