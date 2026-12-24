import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/network/api_exception_l10n.dart';
import 'package:nizom_crm_mobile/core/subscription/subscription_provider.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/utils/amount_input.dart';
import 'package:nizom_crm_mobile/features/groups/domain/group_student.dart';
import 'package:nizom_crm_mobile/features/groups/presentation/providers/group_member_actions.dart';
import 'package:nizom_crm_mobile/features/students/domain/top_up_amount.dart';
import 'package:nizom_crm_mobile/shared/forms/form_feedback.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_error_plate.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_sheet.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_sheet_frame.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_text_field.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_toast.dart';
import 'package:nizom_crm_mobile/shared/widgets/sheet_submit.dart';
import 'package:nizom_crm_mobile/shared/widgets/toast_event.dart';
import 'package:nizom_crm_mobile/shared/widgets/unsaved_sheet_guard.dart';

/// The student's discount in the group (`discounts.md`): so many somoni off each month, not a
/// percent. Saving replaces the discount the student had; "Remove" takes it off. When this month
/// is already paid the server moves the difference on the wallet at once.
class GroupDiscountSheet extends ConsumerStatefulWidget {
  const GroupDiscountSheet({
    super.key,
    required this.groupId,
    required this.student,
  });

  final int groupId;
  final GroupStudent student;

  static Future<void> show(
    BuildContext context, {
    required int groupId,
    required GroupStudent student,
  }) => showAppSheet<bool>(
    context,
    guarded: true,
    builder: (_) => GroupDiscountSheet(groupId: groupId, student: student),
  );

  @override
  ConsumerState<GroupDiscountSheet> createState() => _GroupDiscountSheetState();
}

class _GroupDiscountSheetState extends ConsumerState<GroupDiscountSheet>
    with SheetSubmit<GroupDiscountSheet> {
  late final _amount = TextEditingController(
    text: switch (widget.student.discountAmount) {
      final amount? => formatAmountInput(amount),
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
    final actions = ref.read(groupMemberActionsProvider);
    await submitAndClose(() async {
      await actions.setDiscount(
        widget.groupId,
        widget.student.studentId,
        amount,
      );
      messenger.showSuccess(l10n.groupDiscountSaved);
    });
  }

  Future<void> _remove(int discountId) async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final actions = ref.read(groupMemberActionsProvider);
    await submitAndClose(() async {
      await actions.removeDiscount(
        widget.groupId,
        widget.student.studentId,
        discountId,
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
    final discountId = widget.student.discountId;
    final theme = Theme.of(context);
    const gap = SizedBox(height: AppSpacing.s3);

    return UnsavedSheetGuard(
      values: () => [_amount.text],
      isBusy: submitting,
      child: AppSheetFrame(
        title: l10n.groupStudentDiscount,
        subtitle: widget.student.fullName,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppTextField(
              controller: _amount,
              label: l10n.groupDiscountAmount,
              hint: '0',
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              inputFormatters: [const AmountInputFormatter()],
              enabled: enabled,
              hasError: invalid,
              onChanged: (_) => clearSubmitError(),
            ),
            const SizedBox(height: AppSpacing.s1),
            Text(
              invalid ? l10n.groupDiscountInvalid : l10n.groupDiscountNote,
              style: theme.textTheme.bodySmall?.copyWith(
                color: invalid
                    ? theme.colorScheme.error
                    : theme.colorScheme.onSurfaceVariant,
              ),
            ),
            if (error != null) ...[
              gap,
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
            if (discountId != null) ...[
              const SizedBox(height: AppSpacing.s2),
              AppButton(
                label: l10n.groupDiscountRemove,
                variant: AppButtonVariant.dangerOutline,
                locked: isReadOnly,
                onPressed: submitting ? null : () => _remove(discountId),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
