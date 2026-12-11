import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/auth/auth_controller.dart';
import 'package:nizom_crm_mobile/core/enums/group_status.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/navigation/app_modules.dart';
import 'package:nizom_crm_mobile/core/permissions/role.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/groups/domain/group.dart';
import 'package:nizom_crm_mobile/features/groups/domain/group_form.dart';
import 'package:nizom_crm_mobile/features/groups/presentation/providers/groups_card_stats_provider.dart';
import 'package:nizom_crm_mobile/features/groups/presentation/providers/groups_filter_provider.dart';
import 'package:nizom_crm_mobile/features/groups/presentation/providers/groups_list_provider.dart';
import 'package:nizom_crm_mobile/features/groups/presentation/widgets/group_form_sheet.dart';
import 'package:nizom_crm_mobile/features/groups/presentation/widgets/groups_sort_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_icon_button.dart';

/// The title of the groups list: "My groups" (staff: "Groups"), under it for a mentor "38 students
/// · average attendance 89%", and on the right the mentor's students and the order of the list.
/// The branch's admin and manager get "New group" there instead.
class GroupsHeader extends ConsumerWidget {
  const GroupsHeader({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final role = ref.watch(currentRoleProvider);
    final mentor = role == Role.mentor;
    final own = mentor || role == Role.student;
    final summary = mentor ? _summary(context, ref) : null;

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.screenH,
        AppSpacing.s4,
        AppSpacing.screenH,
        AppSpacing.s3,
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  own ? l10n.groupsMineTitle : l10n.navGroups,
                  style: theme.textTheme.titleLarge,
                ),
                if (summary != null)
                  Text(
                    summary,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
              ],
            ),
          ),
          if (mentor) ...[
            const SizedBox(width: AppSpacing.s2),
            AppIconButton(
              icon: LucideIcons.graduationCap,
              tooltip: l10n.myStudentsTitle,
              onPressed: () => context.push(AppRoutes.myStudents),
            ),
            const SizedBox(width: AppSpacing.s2),
            const GroupsSortButton(),
          ],
          if (canManageGroups(role)) ...[
            const SizedBox(width: AppSpacing.s2),
            AppIconButton(
              icon: LucideIcons.plus,
              variant: AppIconButtonVariant.primary,
              tooltip: l10n.groupCreateTitle,
              onPressed: () => GroupFormSheet.create(context),
            ),
          ],
        ],
      ),
    );
  }

  /// Counted from the active groups, and only when all of them are on the phone: a part of them
  /// would give a wrong number. A cluster roster is shared by its subgroups, so it counts once.
  String? _summary(BuildContext context, WidgetRef ref) {
    final filter = ref.watch(groupsFilterProvider);
    final page = ref.watch(groupsListProvider).value;
    if (page == null ||
        page.hasNextPage ||
        page.items.isEmpty ||
        filter.status != GroupStatus.active ||
        filter.search.isNotEmpty ||
        filter.courseId != null) {
      return null;
    }

    final clusters = <String>{};
    var students = 0;
    for (final Group group in page.items) {
      final cluster = group.clusterGroupName;
      if (group.isCluster && cluster != null && !clusters.add(cluster)) {
        continue;
      }
      students += group.currentStudentsCount;
    }

    final percents = [
      for (final group in page.items)
        ?ref.watch(groupCardStatsProvider(group.id)).value?.attendancePercent,
    ];
    return [
      context.l10n.studentsCount(students),
      if (percents.isNotEmpty)
        context.l10n.groupsAverageAttendance(
          (percents.reduce((a, b) => a + b) / percents.length).round(),
        ),
    ].join(' · ');
  }
}
