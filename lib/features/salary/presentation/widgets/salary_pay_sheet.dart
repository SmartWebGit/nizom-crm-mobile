import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/enums/payment_method.dart';
import 'package:nizom_crm_mobile/core/enums/payment_method_label.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/network/api_exception.dart';
import 'package:nizom_crm_mobile/core/network/api_exception_l10n.dart';
import 'package:nizom_crm_mobile/core/network/idempotency.dart';
import 'package:nizom_crm_mobile/core/subscription/subscription_provider.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/utils/format.dart';
import 'package:nizom_crm_mobile/features/salary/domain/payroll_failures.dart';
import 'package:nizom_crm_mobile/features/salary/presentation/providers/salary_providers.dart';
import 'package:nizom_crm_mobile/features/salary/presentation/widgets/salary_bulk_failures_sheet.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_choice_chips.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_error_plate.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_select.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_sheet.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_sheet_frame.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_text_field.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_toast.dart';
import 'package:nizom_crm_mobile/shared/widgets/sheet_submit.dart';
import 'package:nizom_crm_mobile/shared/widgets/toast_event.dart';
import 'package:nizom_crm_mobile/shared/widgets/unsaved_sheet_guard.dart';

/// "Pay": the method and a note for one record or for every approved one of the month. Money
/// leaves the cash desk, so a single payout carries one `Idempotency-Key` per press (the same on a
/// resend, a new one after the form changes); the bulk one is answered record by record.
class SalaryPaySheet extends ConsumerStatefulWidget {
  const SalaryPaySheet({
    super.key,
    required this.recordIds,
    required this.amount,
  });

  /// The records to pay; more than one is a bulk payout.
  final List<int> recordIds;

  /// What goes out in all.
  final num amount;

  static Future<bool> show(
    BuildContext context, {
    required List<int> recordIds,
    required num amount,
  }) async {
    final paid = await showAppSheet<bool>(
      context,
      guarded: true,
      builder: (_) => SalaryPaySheet(recordIds: recordIds, amount: amount),
    );
    return paid ?? false;
  }

  @override
  ConsumerState<SalaryPaySheet> createState() => _SalaryPaySheetState();
}

class _SalaryPaySheetState extends ConsumerState<SalaryPaySheet>
    with SheetSubmit<SalaryPaySheet> {
  final _notes = TextEditingController();
  PaymentMethod _method = PaymentMethod.cash;
  String? _idempotencyKey;

  @override
  void dispose() {
    _notes.dispose();
    super.dispose();
  }

  void _changed() {
    _idempotencyKey = null;
    clearSubmitError();
  }

  Future<void> _submit() async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final actions = ref.read(salaryActionsProvider);
    final notes = _notes.text.trim();
    final key = _idempotencyKey ??= createIdempotencyKey();
    final root = Navigator.of(context, rootNavigator: true);
    PayrollBulkResult? partial;
    await submitAndClose(() async {
      if (widget.recordIds.length == 1) {
        try {
          await actions.pay(
            widget.recordIds.single,
            method: _method,
            notes: notes,
            idempotencyKey: key,
          );
        } on ApiException catch (error) {
          if (error.code == idempotencyKeyReusedCode) _idempotencyKey = null;
          rethrow;
        }
        messenger.showSuccess(l10n.salaryPaid, event: ToastEvent.moneyOut);
        return;
      }
      final result = await actions.payBulk(
        widget.recordIds,
        method: _method,
        notes: notes,
      );
      if (result.succeeded == 0) {
        // Nothing went through: keep the form and say why.
        throw ApiException(
          kind: ApiErrorKind.badRequest,
          statusCode: 400,
          // Nobody was paid: the form stays, with each one's reason above the button.
          serverMessage: [
            for (final failure in result.failures)
              '${failure.name}: ${failure.message ?? l10n.salaryBulkNoReason}',
          ].join('\n'),
        );
      }
      if (result.failed == 0) {
        messenger.showSuccess(
          l10n.salaryPaidMany(result.succeeded),
          event: ToastEvent.moneyOut,
        );
      } else {
        partial = result;
      }
    });
    // After this sheet is gone: it would be the one closed otherwise.
    if (partial case final result? when root.mounted) {
      unawaited(SalaryBulkFailuresSheet.show(root.context, result));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isReadOnly = ref.watch(isReadOnlyProvider);
    final enabled = !submitting && !isReadOnly;
    final error = submitError;
    return UnsavedSheetGuard(
      isBusy: submitting,
      values: () => [_method, _notes.text.trim()],
      child: AppSheetFrame(
        title: l10n.salaryPayTitle,
        subtitle: l10n.salaryPaySubtitle(
          widget.recordIds.length,
          formatTjs(widget.amount),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppChoiceChips<PaymentMethod>(
              label: l10n.salaryPayMethod,
              options: [
                for (final method in PaymentMethod.values)
                  AppSelectOption(value: method, label: method.label(l10n)),
              ],
              value: _method,
              enabled: enabled,
              onChanged: (method) {
                _method = method;
                _changed();
              },
            ),
            const SizedBox(height: AppSpacing.s3),
            AppTextField(
              controller: _notes,
              label: l10n.salaryPayNote,
              hint: l10n.fieldOptional,
              enabled: enabled,
              minLines: 2,
              maxLines: 3,
              onChanged: (_) => _changed(),
            ),
            if (error != null) ...[
              const SizedBox(height: AppSpacing.s3),
              AppErrorPlate(
                message: formReasonMessage(
                  l10n,
                  error,
                  fallback: l10n.salaryPayError,
                ),
              ),
            ],
            const SizedBox(height: AppSpacing.s5),
            AppButton(
              label:
                  '${l10n.salaryPaySubmit(formatTjs(widget.amount))} · '
                  '${_method.label(l10n)}',
              variant: AppButtonVariant.success,
              loading: submitting,
              locked: isReadOnly,
              onPressed: submitting ? null : _submit,
            ),
          ],
        ),
      ),
    );
  }
}
