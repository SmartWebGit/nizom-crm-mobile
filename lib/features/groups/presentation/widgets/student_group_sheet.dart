import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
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
import 'package:nizom_crm_mobile/features/profile/domain/student_group_overview_item.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/providers/user_profile_provider.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_error_plate.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_select.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_sheet.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_sheet_frame.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_toast.dart';
import 'package:nizom_crm_mobile/shared/widgets/sheet_submit.dart';

/// One student into a running course group of the branch: "Move to another group" from a group
/// (the days already paid count there; the server's summary is shown after), or "Add to a group"
/// from the student's card (a started group takes the first period from the wallet). The groups the
/// student is in now are not offered.
class StudentGroupSheet extends ConsumerStatefulWidget {
  const StudentGroupSheet({
    super.key,
    required this.studentId,
    required this.studentName,
    this.fromGroupId,
  });

  final int studentId;
  final String studentName;

  /// The group the student leaves; `null` adds them to one more.
  final int? fromGroupId;

  /// Moves the student out of [groupId]; `true` once moved.
  static Future<bool?> transfer(
    BuildContext context, {
    required int groupId,
    required int studentId,
    required String studentName,
  }) => showAppSheet<bool>(
    context,
    builder: (_) => StudentGroupSheet(
      studentId: studentId,
      studentName: studentName,
      fromGroupId: groupId,
    ),
  );

  /// Adds the student to one more group.
  static Future<bool?> add(
    BuildContext context, {
    required int studentId,
    required String studentName,
  }) => showAppSheet<bool>(
    context,
    builder: (_) =>
        StudentGroupSheet(studentId: studentId, studentName: studentName),
  );

  @override
  ConsumerState<StudentGroupSheet> createState() => _StudentGroupSheetState();
}

class _StudentGroupSheetState extends ConsumerState<StudentGroupSheet>
    with SheetSubmit<StudentGroupSheet> {
  int? _targetId;
  bool _tried = false;
  bool _askFirstPeriod = false;
  FirstPeriod? _firstPeriod;

  bool get _isTransfer => widget.fromGroupId != null;

  Future<void> _submit() async {
    final target = _targetId;
    if (target == null) {
      setState(() => _tried = true);
      return;
    }
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final actions = ref.read(groupMemberActionsProvider);
    final from = widget.fromGroupId;
    await submitAndClose(() async {
      try {
        if (from != null) {
          final summary = await actions.transfer(
            from,
            target,
            widget.studentId,
            firstPeriod: _firstPeriod,
          );
          messenger.showSuccess(summary ?? l10n.groupTransferred);
        } else {
          await actions.addStudents(target, [
            widget.studentId,
          ], firstPeriod: _firstPeriod);
          messenger.showSuccess(l10n.studentAddedToGroup);
        }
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
    final joined = {
      ?widget.fromGroupId,
      for (final membership
          in ref.watch(studentGroupsOverviewProvider(widget.studentId)).value ??
              const <StudentGroupOverviewItem>[])
        if (membership.isActiveMembership && !membership.isCluster)
          membership.groupId,
    };
    final error = submitError;
    const gap = SizedBox(height: AppSpacing.s3);

    return AppSheetFrame(
      title: _isTransfer ? l10n.groupStudentTransfer : l10n.studentAddToGroup,
      subtitle: widget.studentName,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppSelect<int>(
            label: _isTransfer
                ? l10n.groupTransferTarget
                : l10n.groupTransferPick,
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
                if (!joined.contains(group.id))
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
            _isTransfer ? l10n.groupTransferHint : l10n.studentAddToGroupHint,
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
                fallback: _isTransfer
                    ? l10n.groupTransferError
                    : l10n.groupAddStudentsError,
              ),
            ),
          ],
          const SizedBox(height: AppSpacing.s5),
          AppButton(
            label: _isTransfer
                ? l10n.groupTransferSubmit
                : l10n.groupAddStudentsSubmit(1),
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
