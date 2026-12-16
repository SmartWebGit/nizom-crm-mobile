import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/subscription/subscription_provider.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/clusters/domain/cluster_group.dart';
import 'package:nizom_crm_mobile/features/clusters/domain/cohort_student.dart';
import 'package:nizom_crm_mobile/features/clusters/presentation/providers/cohort_providers.dart';
import 'package:nizom_crm_mobile/features/clusters/presentation/widgets/cohort_add_students_sheet.dart';
import 'package:nizom_crm_mobile/features/clusters/presentation/widgets/cohort_student_row.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/async_block.dart';
import 'package:nizom_crm_mobile/shared/widgets/section_divider.dart';
import 'package:nizom_crm_mobile/shared/widgets/skeleton_tile_list.dart';

/// "Students" of a cluster group for the staff, with "Add students" under them, then "Left" when
/// somebody left. They study in every subgroup at once.
class CohortStudentsBlock extends ConsumerWidget {
  const CohortStudentsBlock({super.key, required this.cohort});

  final ClusterGroup cohort;

  Widget _rows(List<CohortStudent> students) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      for (final (index, student) in students.indexed) ...[
        if (index > 0) const SizedBox(height: AppSpacing.s1h),
        CohortStudentRow(cohortId: cohort.id, student: student),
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

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionDivider(label: l10n.groupStudents),
        const SizedBox(height: AppSpacing.s2),
        AsyncBlock<List<CohortStudent>>(
          value: ref.watch(cohortStudentsProvider(cohort.id)),
          onRetry: () => ref.invalidate(cohortStudentsProvider(cohort.id)),
          loading: const SkeletonTileList(),
          isEmpty: (students) => students.isEmpty,
          emptyMessage: l10n.clustersStudentsEmpty,
          data: _rows,
        ),
        const SizedBox(height: AppSpacing.s3),
        AppButton(
          label: l10n.groupAddStudents,
          icon: LucideIcons.userPlus,
          variant: AppButtonVariant.outline,
          size: AppButtonSize.medium,
          locked: isReadOnly,
          onPressed: () => CohortAddStudentsSheet.show(context, cohort),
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
