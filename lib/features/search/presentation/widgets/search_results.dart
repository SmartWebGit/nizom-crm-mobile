import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/navigation/app_modules.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/candidates/presentation/widgets/candidate_row.dart';
import 'package:nizom_crm_mobile/features/candidates/presentation/widgets/candidate_sheet.dart';
import 'package:nizom_crm_mobile/features/clusters/presentation/widgets/cluster_group_card.dart';
import 'package:nizom_crm_mobile/features/courses/presentation/widgets/course_group_row.dart';
import 'package:nizom_crm_mobile/features/employees/presentation/widgets/employee_list_row.dart';
import 'package:nizom_crm_mobile/features/mentors/presentation/widgets/mentor_list_row.dart';
import 'package:nizom_crm_mobile/features/search/presentation/providers/search_providers.dart';
import 'package:nizom_crm_mobile/features/search/presentation/widgets/search_block.dart';
import 'package:nizom_crm_mobile/features/students/presentation/widgets/student_list_row.dart';
import 'package:nizom_crm_mobile/shared/widgets/empty_state.dart';
import 'package:nizom_crm_mobile/shared/widgets/skeleton_tile_list.dart';

/// What the server found, people first: students, applications, groups, cluster groups, mentors,
/// employees. Every role the search is open to may open these lists.
class SearchResults extends ConsumerWidget {
  const SearchResults({super.key, required this.foundAbove});

  /// Screens or actions with this name are listed above: an empty answer is no "Nothing found".
  final bool foundAbove;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final students = ref.watch(searchStudentsProvider);
    final candidates = ref.watch(searchCandidatesProvider);
    final groups = ref.watch(searchGroupsProvider);
    final cohorts = ref.watch(searchCohortsProvider);
    final mentors = ref.watch(searchMentorsProvider);
    final employees = ref.watch(searchEmployeesProvider);

    final lists = [students, candidates, groups, cohorts, mentors, employees];
    final found = lists.any(
      (list) => list.hasError || (list.value?.data.isNotEmpty ?? false),
    );
    final refreshing = found && lists.any((list) => list.isLoading);
    // With rows on the screen only a list that has never answered is worth a skeleton.
    final waiting = found
        ? lists.any((list) => !list.hasValue && !list.hasError)
        : lists.any((list) => list.isLoading);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (refreshing)
          const Padding(
            padding: EdgeInsets.only(bottom: AppSpacing.s2),
            child: LinearProgressIndicator(minHeight: 2),
          ),
        SearchBlock(
          label: l10n.navStudents,
          value: students,
          onRetry: () => ref.invalidate(searchStudentsProvider),
          row: (student) => StudentListRow(student: student),
        ),
        SearchBlock(
          label: l10n.candidatesTitle,
          value: candidates,
          onRetry: () => ref.invalidate(searchCandidatesProvider),
          row: (candidate) => CandidateRow(
            candidate: candidate,
            onTap: () async {
              FocusScope.of(context).unfocus();
              await CandidateSheet.show(context, candidate);
              // The status may have changed there.
              if (context.mounted) ref.invalidate(searchCandidatesProvider);
            },
          ),
        ),
        SearchBlock(
          label: l10n.navGroups,
          value: groups,
          onRetry: () => ref.invalidate(searchGroupsProvider),
          row: (group) => CourseGroupRow(group: group),
        ),
        SearchBlock(
          label: l10n.clustersCohortsTitle,
          value: cohorts,
          onRetry: () => ref.invalidate(searchCohortsProvider),
          row: (cohort) => ClusterGroupCard(
            cluster: cohort,
            onTap: () {
              FocusScope.of(context).unfocus();
              context.push(AppRoutes.cohort(cohort.id));
            },
          ),
        ),
        SearchBlock(
          label: l10n.mentorsTitle,
          value: mentors,
          onRetry: () => ref.invalidate(searchMentorsProvider),
          row: (mentor) => MentorListRow(mentor: mentor),
        ),
        SearchBlock(
          label: l10n.employeesTitle,
          value: employees,
          onRetry: () => ref.invalidate(searchEmployeesProvider),
          row: (employee) => EmployeeListRow(employee: employee),
        ),
        if (waiting)
          const SkeletonTileList()
        else if (!found && !foundAbove)
          EmptyState(
            message: l10n.optionsNothingFound,
            icon: LucideIcons.searchX,
          ),
      ],
    );
  }
}
