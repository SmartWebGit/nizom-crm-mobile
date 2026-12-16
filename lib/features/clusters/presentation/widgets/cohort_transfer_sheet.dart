import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/network/api_exception_l10n.dart';
import 'package:nizom_crm_mobile/core/subscription/subscription_provider.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/clusters/domain/cohort_student.dart';
import 'package:nizom_crm_mobile/features/clusters/domain/named_item.dart';
import 'package:nizom_crm_mobile/features/clusters/presentation/providers/cohort_actions.dart';
import 'package:nizom_crm_mobile/features/clusters/presentation/providers/cohort_providers.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_error_plate.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_select.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_sheet.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_sheet_frame.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_toast.dart';
import 'package:nizom_crm_mobile/shared/widgets/sheet_submit.dart';

/// "Move to another group": a student of one cluster group goes to another
/// (`POST /api/ClusterGroup/transfer`).
class CohortTransferSheet extends ConsumerStatefulWidget {
  const CohortTransferSheet({
    super.key,
    required this.cohortId,
    required this.student,
  });

  final int cohortId;
  final CohortStudent student;

  static Future<void> show(
    BuildContext context, {
    required int cohortId,
    required CohortStudent student,
  }) => showAppSheet<bool>(
    context,
    builder: (_) => CohortTransferSheet(cohortId: cohortId, student: student),
  );

  @override
  ConsumerState<CohortTransferSheet> createState() =>
      _CohortTransferSheetState();
}

class _CohortTransferSheetState extends ConsumerState<CohortTransferSheet>
    with SheetSubmit<CohortTransferSheet> {
  int? _target;

  Future<void> _submit() async {
    final target = _target;
    if (target == null) return;
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final actions = ref.read(cohortActionsProvider);
    await submitAndClose(() async {
      await actions.transfer(widget.cohortId, target, widget.student.studentId);
      messenger.showSuccess(l10n.clustersTransferred);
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
      subtitle: widget.student.studentName,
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
              clearSubmitError();
            },
          ),
          if (error != null) ...[
            const SizedBox(height: AppSpacing.s3),
            AppErrorPlate(
              message: formReasonMessage(
                l10n,
                error,
                fallback: l10n.clustersTransferError,
              ),
            ),
          ],
          const SizedBox(height: AppSpacing.s5),
          AppButton(
            label: l10n.clustersTransferSubmit,
            loading: submitting,
            locked: isReadOnly,
            onPressed: _target == null || submitting ? null : _submit,
          ),
        ],
      ),
    );
  }
}
