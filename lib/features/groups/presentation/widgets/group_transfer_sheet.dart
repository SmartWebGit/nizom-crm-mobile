import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/enums/group_status.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/network/api_exception.dart';
import 'package:nizom_crm_mobile/core/network/api_exception_l10n.dart';
import 'package:nizom_crm_mobile/core/subscription/subscription_provider.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/groups/data/student_group_repository.dart';
import 'package:nizom_crm_mobile/features/groups/domain/first_period.dart';
import 'package:nizom_crm_mobile/features/groups/domain/group_option.dart';
import 'package:nizom_crm_mobile/features/groups/presentation/providers/group_member_actions.dart';
import 'package:nizom_crm_mobile/features/groups/presentation/providers/group_pickers_provider.dart';
import 'package:nizom_crm_mobile/features/groups/presentation/widgets/join_first_period_chips.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_error_plate.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_select.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_sheet.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_sheet_frame.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_toast.dart';
import 'package:nizom_crm_mobile/shared/widgets/sheet_submit.dart';

/// "Move to another group": the student leaves this group and joins the picked one; the days
/// already paid count there. The server's summary (a payment to check by hand, a price
/// difference) is shown after the move.
class GroupTransferSheet extends ConsumerStatefulWidget {
  const GroupTransferSheet({
    super.key,
    required this.groupId,
    required this.studentId,
    required this.studentName,
  });

  final int groupId;
  final int studentId;
  final String studentName;

  static Future<bool?> show(
    BuildContext context, {
    required int groupId,
    required int studentId,
    required String studentName,
  }) => showAppSheet<bool>(
    context,
    builder: (_) => GroupTransferSheet(
      groupId: groupId,
      studentId: studentId,
      studentName: studentName,
    ),
  );

  @override
  ConsumerState<GroupTransferSheet> createState() => _GroupTransferSheetState();
}

class _GroupTransferSheetState extends ConsumerState<GroupTransferSheet>
    with SheetSubmit<GroupTransferSheet> {
  int? _targetId;
  bool _tried = false;
  bool _askFirstPeriod = false;
  FirstPeriod? _firstPeriod;

  Future<void> _submit() async {
    final target = _targetId;
    if (target == null) {
      setState(() => _tried = true);
      return;
    }
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final actions = ref.read(groupMemberActionsProvider);
    await submitAndClose(() async {
      try {
        final summary = await actions.transfer(
          widget.groupId,
          target,
          widget.studentId,
          firstPeriod: _firstPeriod,
        );
        messenger.showSuccess(summary ?? l10n.groupTransferred);
      } on ApiException catch (error) {
        if (error.code == StudentGroupRepository.firstPeriodRequiredCode) {
          setState(() => _askFirstPeriod = true);
        }
        rethrow;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isReadOnly = ref.watch(isReadOnlyProvider);
    final enabled = !submitting && !isReadOnly;
    final options = ref.watch(groupOptionsProvider);
    final error = submitError;
    const gap = SizedBox(height: AppSpacing.s3);

    return AppSheetFrame(
      title: l10n.groupStudentTransfer,
      subtitle: widget.studentName,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppSelect<int>(
            label: l10n.groupTransferTarget,
            hint: options.isLoading ? l10n.loadingLabel : l10n.groupFormPick,
            labelAbove: true,
            enabled: enabled && options.hasValue,
            errorText: _tried && _targetId == null
                ? l10n.groupTransferMissing
                : options.hasError
                ? errorMessage(l10n, options.error!)
                : null,
            options: [
              for (final group in options.value ?? const <GroupOption>[])
                if (group.id != widget.groupId &&
                    group.status != GroupStatus.completed)
                  AppSelectOption(value: group.id, label: group.name),
            ],
            value: _targetId,
            onChanged: (id) {
              _targetId = id;
              _firstPeriod = null;
              _askFirstPeriod = false;
              clearSubmitError();
            },
          ),
          const SizedBox(height: AppSpacing.s2),
          Text(
            l10n.groupTransferHint,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
          if (_askFirstPeriod) ...[
            gap,
            JoinFirstPeriodChips(
              value: _firstPeriod,
              enabled: enabled,
              onChanged: (period) {
                _firstPeriod = period;
                clearSubmitError();
              },
            ),
          ],
          if (error != null) ...[
            gap,
            AppErrorPlate(
              message: formReasonMessage(
                l10n,
                error,
                fallback: l10n.groupTransferError,
              ),
            ),
          ],
          const SizedBox(height: AppSpacing.s5),
          AppButton(
            label: l10n.groupTransferSubmit,
            loading: submitting,
            locked: isReadOnly,
            onPressed: submitting || (_askFirstPeriod && _firstPeriod == null)
                ? null
                : _submit,
          ),
        ],
      ),
    );
  }
}
