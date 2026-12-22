import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/network/api_exception.dart';
import 'package:nizom_crm_mobile/core/network/api_exception_l10n.dart';
import 'package:nizom_crm_mobile/core/subscription/subscription_provider.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/groups/data/join_preview_repository.dart';
import 'package:nizom_crm_mobile/features/groups/domain/first_period.dart';
import 'package:nizom_crm_mobile/features/groups/domain/group_option.dart';
import 'package:nizom_crm_mobile/features/groups/domain/transfer_preview.dart';
import 'package:nizom_crm_mobile/features/groups/presentation/providers/group_member_actions.dart';
import 'package:nizom_crm_mobile/features/groups/presentation/providers/group_pickers_provider.dart';
import 'package:nizom_crm_mobile/features/groups/presentation/providers/join_preview_provider.dart';
import 'package:nizom_crm_mobile/features/groups/presentation/widgets/join_preview_block.dart';
import 'package:nizom_crm_mobile/features/groups/presentation/widgets/transfer_sheet.dart';
import 'package:nizom_crm_mobile/features/profile/domain/student_group_overview_item.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/providers/user_profile_provider.dart';
import 'package:nizom_crm_mobile/shared/forms/form_feedback.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_error_plate.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_select.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_sheet.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_sheet_frame.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_toast.dart';
import 'package:nizom_crm_mobile/shared/widgets/sheet_submit.dart';

/// "Add to a group" from the student's card: one more running course group of the branch, with what
/// joining it today charges. The groups the student is in now are not offered. Moving from a group
/// to another one is [TransferSheet], opened from here too.
class StudentGroupSheet extends ConsumerStatefulWidget {
  const StudentGroupSheet({
    super.key,
    required this.studentId,
    required this.studentName,
  });

  final int studentId;
  final String studentName;

  /// Moves the student out of [groupId]; `true` once moved.
  static Future<bool?> transfer(
    BuildContext context, {
    required int groupId,
    required int studentId,
    required String studentName,
  }) => TransferSheet.show(
    context,
    kind: TransferKind.group,
    sourceId: groupId,
    studentIds: [studentId],
    subtitle: studentName,
  );

  /// Moves the ticked students out of [groupId] in one go; `true` once moved.
  static Future<bool?> transferMany(
    BuildContext context, {
    required int groupId,
    required List<int> studentIds,
  }) => TransferSheet.show(
    context,
    kind: TransferKind.group,
    sourceId: groupId,
    studentIds: studentIds,
    subtitle: context.l10n.studentsCount(studentIds.length),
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
  FirstPeriod? _firstPeriod;

  JoinTarget _join(int groupId) => (
    kind: TransferKind.group,
    targetId: groupId,
    studentId: widget.studentId,
  );

  Future<void> _submit(FirstPeriod? firstPeriod) async {
    final target = _targetId;
    if (target == null) {
      setState(() => _tried = true);
      return invalidFormFeedback();
    }
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final actions = ref.read(groupMemberActionsProvider);
    await submitAndClose(() async {
      try {
        await actions.addStudents(target, [
          widget.studentId,
        ], firstPeriod: firstPeriod);
      } on ApiException catch (error) {
        // It became the activation day since the preview: read it again, it asks for the choice.
        if (error.code == firstPeriodRequiredCode) {
          ref.invalidate(joinPreviewProvider(_join(target)));
        }
        rethrow;
      }
      messenger.showSuccess(l10n.studentAddedToGroup);
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isReadOnly = ref.watch(isReadOnlyProvider);
    final enabled = !submitting && !isReadOnly;
    final options = ref.watch(groupOptionsProvider);
    final joined = {
      for (final membership
          in ref.watch(studentGroupsOverviewProvider(widget.studentId)).value ??
              const <StudentGroupOverviewItem>[])
        if (membership.isActiveMembership && !membership.isCluster)
          membership.groupId,
    };
    final target = _targetId;
    final preview = target == null
        ? null
        : ref.watch(joinPreviewProvider(_join(target)));
    final data = preview?.value;
    final waiting =
        (preview?.isLoading ?? false) ||
        (data?.choiceRequired == true && _firstPeriod == null);
    final error = submitError;
    const gap = SizedBox(height: AppSpacing.s3);

    return AppSheetFrame(
      title: l10n.studentAddToGroup,
      subtitle: widget.studentName,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppSelect<int>(
            label: l10n.groupTransferPick,
            hint: options.isLoading ? l10n.loadingLabel : l10n.groupFormPick,
            labelAbove: true,
            enabled: enabled && options.hasValue,
            errorText: _tried && target == null
                ? l10n.groupTransferMissing
                : options.hasError
                ? errorMessage(l10n, options.error!)
                : null,
            options: [
              for (final group in options.value ?? const <GroupOption>[])
                if (!joined.contains(group.id))
                  AppSelectOption(value: group.id, label: group.name),
            ],
            value: target,
            onChanged: (id) {
              _targetId = id;
              _firstPeriod = null;
              clearSubmitError();
            },
          ),
          const SizedBox(height: AppSpacing.s2),
          Text(
            l10n.studentAddToGroupHint,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
          if (target != null) ...[
            gap,
            JoinPreviewBlock(
              target: _join(target),
              picked: _firstPeriod,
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
                fallback: l10n.groupAddStudentsError,
              ),
            ),
          ],
          const SizedBox(height: AppSpacing.s5),
          AppButton(
            label: l10n.groupAddStudentsSubmit(1),
            loading: submitting,
            locked: isReadOnly,
            onPressed: submitting || waiting
                ? null
                : () => _submit(data?.toSend(_firstPeriod)),
          ),
        ],
      ),
    );
  }
}
