import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/network/api_exception_l10n.dart';
import 'package:nizom_crm_mobile/core/subscription/subscription_provider.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/utils/amount_input.dart';
import 'package:nizom_crm_mobile/features/clusters/domain/cohort_discount.dart';
import 'package:nizom_crm_mobile/features/clusters/presentation/providers/cohort_actions.dart';
import 'package:nizom_crm_mobile/features/students/domain/top_up_amount.dart';
import 'package:nizom_crm_mobile/shared/forms/form_feedback.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_error_plate.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_text_field.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_toast.dart';
import 'package:nizom_crm_mobile/shared/widgets/sheet_submit.dart';
import 'package:nizom_crm_mobile/shared/widgets/toast_event.dart';
import 'package:nizom_crm_mobile/shared/widgets/unsaved_sheet_guard.dart';

/// The form inside `CohortDiscountSheet`: the amount per month (starting from the [current]
/// discount), "Save" and, when there is a discount, "Remove". Both close the sheet.
class CohortDiscountForm extends ConsumerStatefulWidget {
  const CohortDiscountForm({
    super.key,
    required this.cohortId,
    required this.studentId,
    required this.current,
  });

  final int cohortId;
  final int studentId;

  /// The discount in force, `null` when the student has none.
  final CohortDiscount? current;

  @override
  ConsumerState<CohortDiscountForm> createState() => _CohortDiscountFormState();
}

class _CohortDiscountFormState extends ConsumerState<CohortDiscountForm>
    with SheetSubmit<CohortDiscountForm> {
  late final _amount = TextEditingController(
    text: switch (widget.current) {
      final discount? => formatAmountInput(discount.amount),
      null => '',
    },
  );
  bool _tried = false;

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final amount = parseTopUpAmount(_amount.text);
    if (amount == null) {
      setState(() => _tried = true);
      return invalidFormFeedback();
    }
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final actions = ref.read(cohortActionsProvider);
    await submitAndClose(() async {
      await actions.setDiscount(widget.cohortId, widget.studentId, amount);
      messenger.showSuccess(l10n.groupDiscountSaved);
    });
  }

  Future<void> _remove(int discountId) async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final actions = ref.read(cohortActionsProvider);
    await submitAndClose(() async {
      await actions.removeDiscount(
        widget.cohortId,
        discountId,
        studentId: widget.studentId,
      );
      messenger.showSuccess(
        l10n.groupDiscountRemoved,
        event: ToastEvent.removed,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isReadOnly = ref.watch(isReadOnlyProvider);
    final enabled = !submitting && !isReadOnly;
    final error = submitError;
    final invalid = _tried && parseTopUpAmount(_amount.text) == null;
    final discount = widget.current;
    final theme = Theme.of(context);

    return UnsavedSheetGuard(
      values: () => [_amount.text],
      isBusy: submitting,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppTextField(
            controller: _amount,
            label: l10n.groupDiscountAmount,
            hint: '0',
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: [const AmountInputFormatter()],
            enabled: enabled,
            hasError: invalid,
            onChanged: (_) => clearSubmitError(),
          ),
          const SizedBox(height: AppSpacing.s1),
          Text(
            invalid ? l10n.groupDiscountInvalid : l10n.cohortDiscountNote,
            style: theme.textTheme.bodySmall?.copyWith(
              color: invalid
                  ? theme.colorScheme.error
                  : theme.colorScheme.onSurfaceVariant,
            ),
          ),
          if (error != null) ...[
            const SizedBox(height: AppSpacing.s3),
            AppErrorPlate(
              message: formReasonMessage(
                l10n,
                error,
                fallback: l10n.groupDiscountError,
              ),
            ),
          ],
          const SizedBox(height: AppSpacing.s5),
          AppButton(
            label: l10n.studentSaveSubmit,
            loading: submitting,
            locked: isReadOnly,
            onPressed: submitting ? null : _save,
          ),
          if (discount != null) ...[
            const SizedBox(height: AppSpacing.s2),
            AppButton(
              label: l10n.groupDiscountRemove,
              variant: AppButtonVariant.dangerOutline,
              locked: isReadOnly,
              onPressed: enabled ? () => _remove(discount.id) : null,
            ),
          ],
        ],
      ),
    );
  }
}
