import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/network/api_exception.dart';
import 'package:nizom_crm_mobile/core/network/api_exception_l10n.dart';
import 'package:nizom_crm_mobile/core/subscription/subscription_provider.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/clusters/data/cohorts_repository.dart';
import 'package:nizom_crm_mobile/features/clusters/domain/cohort_student.dart';
import 'package:nizom_crm_mobile/features/clusters/domain/named_item.dart';
import 'package:nizom_crm_mobile/features/clusters/presentation/providers/cohort_actions.dart';
import 'package:nizom_crm_mobile/features/clusters/presentation/providers/cohort_providers.dart';
import 'package:nizom_crm_mobile/features/groups/domain/first_period.dart';
import 'package:nizom_crm_mobile/features/groups/presentation/widgets/join_first_period_chips.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_error_plate.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_select.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_sheet.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_sheet_frame.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_toast.dart';
import 'package:nizom_crm_mobile/shared/widgets/sheet_submit.dart';

/// "Move to another group": one student or all the ticked ones of a cluster group go to another
/// (`POST /api/ClusterGroup/transfer`).
class CohortTransferSheet extends ConsumerStatefulWidget {
  const CohortTransferSheet({
    super.key,
    required this.cohortId,
    required this.studentIds,
    required this.subtitle,
  });

  final int cohortId;
  final List<int> studentIds;

  /// Under the title: the student's name, or how many go.
  final String subtitle;

  /// Moves one student; `true` once moved.
  static Future<bool?> show(
    BuildContext context, {
    required int cohortId,
    required CohortStudent student,
  }) => showAppSheet<bool>(
    context,
    builder: (_) => CohortTransferSheet(
      cohortId: cohortId,
      studentIds: [student.studentId],
      subtitle: student.studentName,
    ),
  );

  /// Moves the ticked students in one go; `true` once moved.
  static Future<bool?> showMany(
    BuildContext context, {
    required int cohortId,
    required List<int> studentIds,
  }) => showAppSheet<bool>(
    context,
    builder: (_) => CohortTransferSheet(
      cohortId: cohortId,
      studentIds: studentIds,
      subtitle: context.l10n.studentsCount(studentIds.length),
    ),
  );

  @override
  ConsumerState<CohortTransferSheet> createState() =>
      _CohortTransferSheetState();
}

class _CohortTransferSheetState extends ConsumerState<CohortTransferSheet>
    with SheetSubmit<CohortTransferSheet> {
  int? _target;
  bool _askFirstPeriod = false;
  FirstPeriod? _firstPeriod;

  Future<void> _submit() async {
    final target = _target;
    if (target == null) return;
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final actions = ref.read(cohortActionsProvider);
    await submitAndClose(() async {
      try {
        final summary = await actions.transfer(
          widget.cohortId,
          target,
          widget.studentIds,
          firstPeriod: _firstPeriod,
        );
        messenger.showSuccess(
          summary ??
              (widget.studentIds.length > 1
                  ? l10n.groupTransferredMany
                  : l10n.clustersTransferred),
        );
      } on ApiException catch (error) {
        if (error.code == CohortsRepository.firstPeriodRequiredCode) {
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
    final error = submitError;
    final options = [
      for (final cohort
          in ref.watch(cohortOptionsProvider).value ?? const <NamedItem>[])
        if (cohort.id != widget.cohortId) cohort,
    ];

    return AppSheetFrame(
      title: l10n.clustersTransferTitle,
      subtitle: widget.subtitle,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppSelect<int>(
            label: l10n.clustersTransferTarget,
            labelAbove: true,
            hint: options.isEmpty
                ? l10n.clustersTransferNoOther
                : l10n.groupFormPick,
            enabled: !submitting && !isReadOnly && options.isNotEmpty,
            options: [
              for (final cohort in options)
                AppSelectOption(value: cohort.id, label: cohort.name),
            ],
            value: _target,
            onChanged: (id) {
              _target = id;
              _firstPeriod = null;
              _askFirstPeriod = false;
              clearSubmitError();
            },
          ),
          if (_askFirstPeriod) ...[
            const SizedBox(height: AppSpacing.s3),
            JoinFirstPeriodChips(
              value: _firstPeriod,
              enabled: !submitting && !isReadOnly,
              onChanged: (period) {
                _firstPeriod = period;
                clearSubmitError();
              },
            ),
          ],
          if (error != null) ...[
            const SizedBox(height: AppSpacing.s3),
            AppErrorPlate(
              message: formReasonMessage(
                l10n,
                error,
                fallback: widget.studentIds.length > 1
                    ? l10n.groupTransferErrorMany
                    : l10n.clustersTransferError,
              ),
            ),
          ],
          const SizedBox(height: AppSpacing.s5),
          AppButton(
            label: widget.studentIds.length > 1
                ? l10n.groupTransferMany(widget.studentIds.length)
                : l10n.clustersTransferSubmit,
            loading: submitting,
            locked: isReadOnly,
            onPressed:
                _target == null ||
                    submitting ||
                    (_askFirstPeriod && _firstPeriod == null)
                ? null
                : _submit,
          ),
        ],
      ),
    );
  }
}
