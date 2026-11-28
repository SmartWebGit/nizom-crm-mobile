import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nizom_crm_mobile/core/auth/auth_controller.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/permissions/role.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/groups/domain/group.dart';
import 'package:nizom_crm_mobile/features/groups/domain/group_status.dart';
import 'package:nizom_crm_mobile/features/groups/presentation/providers/groups_card_stats_provider.dart';
import 'package:nizom_crm_mobile/features/groups/presentation/providers/groups_filter_provider.dart';
import 'package:nizom_crm_mobile/features/groups/presentation/providers/groups_list_provider.dart';
import 'package:nizom_crm_mobile/features/groups/presentation/providers/groups_sort_provider.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_popover.dart';

/// The title of the groups list: "My groups" (staff: "Groups"), under it for a mentor "38 students
/// · average attendance 89%", and on the right the order of the list.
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
            const _SortButton(),
          ],
        ],
      ),
    );
  }

  /// Counted from the active groups, and only when all of them are on the phone: a part of them
  /// would give a wrong number. A cluster roster is shared by its subgroups, so it counts once.
  String? _summary(BuildContext context, WidgetRef ref) {
    final filter = ref.watch(groupsFilterProvider);
    final page = ref.watch(groupsListProvider).valueOrNull;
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
        ?ref
            .watch(groupCardStatsProvider(group.id))
            .valueOrNull
            ?.attendancePercent,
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

/// "Next ▾": the three orders of the list in a menu hung from the button.
class _SortButton extends ConsumerWidget {
  const _SortButton();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final sort = ref.watch(groupsSortProvider);

    String label(GroupsSort value) => switch (value) {
      GroupsSort.nextLesson => l10n.groupsSortNext,
      GroupsSort.name => l10n.groupsSortName,
      GroupsSort.lowAttendance => l10n.groupsSortAttendance,
    };

    return Semantics(
      label: l10n.groupsSortTitle,
      child: Builder(
        // The menu hangs from the button itself, so it needs the button's own context.
        builder: (anchor) => AppButton(
          label: switch (sort) {
            GroupsSort.nextLesson => l10n.groupsSortNextShort,
            GroupsSort.name => l10n.groupsSortNameShort,
            GroupsSort.lowAttendance => l10n.groupsSortAttendanceShort,
          },
          icon: Icons.sort_rounded,
          variant: AppButtonVariant.outline,
          size: AppButtonSize.small,
          expanded: false,
          onPressed: () async {
            final picked = await showAppMenu<GroupsSort>(
              anchor,
              items: [
                for (final value in GroupsSort.values)
                  AppMenuItem(
                    value: value,
                    label: label(value),
                    icon: value == sort ? Icons.check_rounded : null,
                  ),
              ],
            );
            if (picked != null) {
              ref.read(groupsSortProvider.notifier).state = picked;
            }
          },
        ),
      ),
    );
  }
}
