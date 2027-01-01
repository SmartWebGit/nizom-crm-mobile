import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/enums/group_status.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/subscription/subscription_provider.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/clusters/domain/cluster_group.dart';
import 'package:nizom_crm_mobile/features/clusters/domain/cohort_student.dart';
import 'package:nizom_crm_mobile/features/clusters/presentation/providers/cohort_providers.dart';
import 'package:nizom_crm_mobile/features/clusters/presentation/providers/cohort_selection_provider.dart';
import 'package:nizom_crm_mobile/features/clusters/presentation/widgets/cohort_add_students_sheet.dart';
import 'package:nizom_crm_mobile/features/clusters/presentation/widgets/cohort_student_row.dart';
import 'package:nizom_crm_mobile/features/clusters/presentation/widgets/cohort_transfer_sheet.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/async_block.dart';
import 'package:nizom_crm_mobile/shared/widgets/section_divider.dart';
import 'package:nizom_crm_mobile/shared/widgets/skeleton_tile_list.dart';
import 'package:nizom_crm_mobile/shared/widgets/student_selection_bar.dart';

/// "Students" of a cluster group for the staff, with "Add students" and "Select" above them, then
/// "Left" when somebody left. They study in every subgroup at once.
class CohortStudentsBlock extends ConsumerWidget {
  const CohortStudentsBlock({super.key, required this.cohort});

  final ClusterGroup cohort;

  Widget _rows(
    List<CohortStudent> students, {
    Set<int>? selection,
    ValueChanged<int>? onToggle,
  }) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      for (final (index, student) in students.indexed) ...[
        if (index > 0) const SizedBox(height: AppSpacing.s1h),
        CohortStudentRow(
          cohortId: cohort.id,
          student: student,
          ticked: selection?.contains(student.studentId),
          onToggle: onToggle == null ? null : () => onToggle(student.studentId),
        ),
      ],
    ],
  );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final isReadOnly = ref.watch(isReadOnlyProvider);
    final left =
        ref.watch(cohortLeftStudentsProvider(cohort.id)).value ??
        const <CohortStudent>[];
    final students =
        ref.watch(cohortStudentsProvider(cohort.id)).value ??
        const <CohortStudent>[];
    final selection = ref.watch(cohortSelectionProvider(cohort.id));
    final ticks = ref.read(cohortSelectionProvider(cohort.id).notifier);
    // Only the ticked ones still in the list count: the list may have changed under the ticks.
    final ticked = selection == null
        ? null
        : {
            for (final s in students)
              if (selection.contains(s.studentId)) s.studentId,
          };
    final adds = cohort.status != GroupStatus.completed;
    final showSelect = selection != null || students.length > 1;
    final addButton = AppButton(
      label: l10n.groupAddStudents,
      icon: LucideIcons.userPlus,
      variant: AppButtonVariant.outline,
      size: AppButtonSize.small,
      locked: isReadOnly,
      onPressed: () => CohortAddStudentsSheet.show(context, cohort),
    );
    final selectBar = StudentSelectionBar(
      selected: ticked,
      locked: isReadOnly,
      onStart: ticks.start,
      onCancel: ticks.stop,
      onSelectAll: () => ticks.setAll([for (final s in students) s.studentId]),
      onTransfer: () async {
        final ids = [...?ticked];
        if (ids.isEmpty) return;
        final moved = await CohortTransferSheet.showMany(
          context,
          cohortId: cohort.id,
          studentIds: ids,
        );
        if (moved == true) {
          ticks.stop();
        }
      },
    );

    final largeText = MediaQuery.textScalerOf(context).scale(1) > 1.2;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionDivider(label: l10n.groupStudents),
        const SizedBox(height: AppSpacing.s2),
        if (adds && showSelect && selection == null && !largeText) ...[
          Row(
            children: [
              Expanded(flex: 3, child: addButton),
              const SizedBox(width: AppSpacing.s2),
              Expanded(flex: 2, child: selectBar),
            ],
          ),
          const SizedBox(height: AppSpacing.s2),
        ] else ...[
          if (adds && selection == null) ...[
            addButton,
            const SizedBox(height: AppSpacing.s2),
          ],
          if (showSelect) ...[selectBar, const SizedBox(height: AppSpacing.s2)],
        ],
        AsyncBlock<List<CohortStudent>>(
          value: ref.watch(cohortStudentsProvider(cohort.id)),
          onRetry: () => ref.invalidate(cohortStudentsProvider(cohort.id)),
          loading: const SkeletonTileList(),
          isEmpty: (students) => students.isEmpty,
          emptyMessage: l10n.clustersStudentsEmpty,
          data: (list) =>
              _rows(list, selection: selection, onToggle: ticks.toggle),
        ),
        if (left.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.s4),
          SectionDivider(label: l10n.clustersLeftTitle),
          const SizedBox(height: AppSpacing.s2),
          _rows(left),
        ],
      ],
    );
  }
}
