import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:nizom_crm_mobile/core/enums/group_status_label.dart';
import 'package:nizom_crm_mobile/core/enums/weekday.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/navigation/app_modules.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/features/groups/domain/group_status.dart';
import 'package:nizom_crm_mobile/features/profile/domain/mentor_dashboard.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/providers/user_profile_provider.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/widgets/mentor_activity_formatter.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/widgets/mentor_salary_card.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/widgets/profile_row_tile.dart';
import 'package:nizom_crm_mobile/l10n/app_localizations.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_card.dart';
import 'package:nizom_crm_mobile/shared/widgets/async_block.dart';
import 'package:nizom_crm_mobile/shared/widgets/kpi_grid.dart';
import 'package:nizom_crm_mobile/shared/widgets/metric_card.dart';
import 'package:nizom_crm_mobile/shared/widgets/skeleton.dart';
import 'package:nizom_crm_mobile/shared/widgets/status_badge.dart';

/// Mentor blocks on `/profile`, ordered strictly per `docs/design/profile-review.md`:
/// KPI 2x2 -> Salary (3 + All -> `/my-salary`) -> My groups (3 + All -> `/groups`) ->
/// Recent lessons (3, no future dates) -> Activity (3, grouped by day, hidden when empty) ->
/// Weekly schedule link row (`/profile/schedule`).
class MentorDashboardSection extends ConsumerWidget {
  const MentorDashboardSection({super.key});

  String _shortTime(String raw) {
    final trimmed = raw.trim();
    return trimmed.length >= 5 ? trimmed.substring(0, 5) : trimmed;
  }

  String _daysLabel(AppLocalizations l10n, String csv) {
    final days = Weekday.parseList(csv);
    if (days.isEmpty) return '';
    return days.map((d) => d.shortLabel(l10n)).join(', ');
  }

  void _openGroup(BuildContext context, int groupId) {
    if (groupId <= 0) return;
    context.push('${AppRoutes.groups}/$groupId');
  }

  List<MentorDashboardLesson> _pastOrTodayLessons(
    List<MentorDashboardLesson> lessons,
  ) {
    final filtered = lessons
        .where(
          (lesson) =>
              lesson.lessonDate == null ||
              !isAfterDushanbeToday(lesson.lessonDate),
        )
        .toList();
    filtered.sort((a, b) {
      final dateA = a.lessonDate;
      final dateB = b.lessonDate;
      if (dateA == null && dateB == null) return 0;
      if (dateA == null) return 1;
      if (dateB == null) return -1;
      final cmp = dateB.compareTo(dateA);
      return cmp != 0 ? cmp : b.lessonId.compareTo(a.lessonId);
    });
    return filtered.take(3).toList(growable: false);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final colors = context.appColors;
    final dashboardAsync = ref.watch(mentorDashboardProvider);
    final payrollAsync = ref.watch(mentorPayrollProvider(null));

    final salaryBlock = AsyncBlock<List<MentorSalaryItem>>(
      value: payrollAsync,
      onRetry: () => ref.invalidate(mentorPayrollProvider(null)),
      isEmpty: (items) => items.isEmpty,
      emptyMessage: l10n.mentorNoSalary,
      emptyIcon: Icons.payments_outlined,
      loading: const _LinesCardSkeleton(),
      data: (items) => MentorSalaryCard(
        salaries: items,
        onShowAll: () => context.push(AppRoutes.mySalary),
      ),
    );

    final kpiBlock = AsyncBlock<MentorDashboard>(
      value: dashboardAsync,
      onRetry: () => ref.invalidate(mentorDashboardProvider),
      loading: const _KpiGridSkeleton(),
      data: (data) => _buildKpiGrid(l10n, data.stats),
    );

    final dashboardFeedBlocks = AsyncBlock<MentorDashboard>(
      value: dashboardAsync,
      onRetry: () => ref.invalidate(mentorDashboardProvider),
      loading: const Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _LinesCardSkeleton(),
          SizedBox(height: AppSpacing.s4),
          _LinesCardSkeleton(),
        ],
      ),
      data: (data) {
        final groupsPreview = data.groups.take(3).toList(growable: false);
        final lessonsPreview = _pastOrTodayLessons(data.recentLessons);
        final activitiesPreview = formatMentorActivities(
          l10n,
          data.recentActivities,
        );

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildGroupsCard(context, theme, l10n, groupsPreview),
            if (lessonsPreview.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.s4),
              _buildLessonsCard(context, theme, l10n, colors, lessonsPreview),
            ],
            if (activitiesPreview.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.s4),
              _buildActivitiesCard(theme, l10n, activitiesPreview),
            ],
            const SizedBox(height: AppSpacing.s4),
            AppCard(
              padding: EdgeInsets.zero,
              child: ProfileRowTile(
                leadingIcon: Icons.calendar_today_outlined,
                iconBackground: colors.primarySoft,
                iconColor: colors.primaryText,
                title: l10n.mentorWeeklySchedule,
                showChevron: true,
                onTap: () => context.push(AppRoutes.profileSchedule),
              ),
            ),
          ],
        );
      },
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        kpiBlock,
        const SizedBox(height: AppSpacing.s4),
        salaryBlock,
        const SizedBox(height: AppSpacing.s4),
        dashboardFeedBlocks,
      ],
    );
  }

  Widget _buildKpiGrid(AppLocalizations l10n, MentorDashboardStats stats) {
    final rating = stats.averageRating;
    return KpiGrid(
      children: [
        MetricCard(
          label: l10n.mentorTotalStudents,
          value: stats.totalStudents.toString(),
          icon: Icons.school_outlined,
        ),
        MetricCard(
          label: l10n.mentorActiveGroups,
          value: stats.activeGroups.toString(),
          icon: Icons.groups_outlined,
        ),
        MetricCard(
          label: l10n.mentorCompletedLessons,
          value: stats.completedLessons.toString(),
          icon: Icons.fact_check_outlined,
        ),
        if (rating != null)
          MetricCard(
            label: l10n.mentorAverageRating,
            value: rating.toStringAsFixed(1),
            icon: Icons.star_outline,
          ),
      ],
    );
  }

  Widget _buildGroupsCard(
    BuildContext context,
    ThemeData theme,
    AppLocalizations l10n,
    List<MentorDashboardGroup> groups,
  ) {
    if (groups.isEmpty) {
      return BlockEmptyCard(
        icon: Icons.groups_outlined,
        message: l10n.mentorNoGroups,
      );
    }

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n.mentorMyGroups,
                  style: theme.textTheme.titleMedium,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: AppSpacing.s2),
              TextButton(
                onPressed: () => context.go(AppRoutes.groups),
                style: TextButton.styleFrom(
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  minimumSize: const Size(0, AppSizes.buttonSmall),
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.s2,
                  ),
                ),
                child: Text(l10n.showAll, maxLines: 1, softWrap: false),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.s3),
          for (var i = 0; i < groups.length; i++) ...[
            if (i > 0) const Divider(height: AppSpacing.s4),
            _buildGroupRow(context, theme, l10n, groups[i]),
          ],
        ],
      ),
    );
  }

  Widget _buildGroupRow(
    BuildContext context,
    ThemeData theme,
    AppLocalizations l10n,
    MentorDashboardGroup group,
  ) {
    final scheme = theme.colorScheme;
    final status = group.status;
    final showStatusException = status != null && status != GroupStatus.active;
    final days = _daysLabel(l10n, group.lessonDays);
    final start = _shortTime(group.startTime);
    final end = _shortTime(group.endTime);
    final timeRange = start.isNotEmpty && end.isNotEmpty ? '$start–$end' : '';
    final schedulePart = [
      if (days.isNotEmpty) days,
      if (timeRange.isNotEmpty) timeRange,
    ].join(' ');
    final courseName = group.courseName.trim();
    final classroom = group.classroomName?.trim() ?? '';
    final subtitle = [
      if (courseName.isNotEmpty) courseName,
      if (schedulePart.isNotEmpty) schedulePart,
      if (classroom.isNotEmpty) classroom,
      l10n.studentsCount(group.studentCount),
    ].join(' · ');

    final canOpen = group.groupId > 0;

    return InkWell(
      borderRadius: AppRadius.smBorder,
      onTap: canOpen ? () => _openGroup(context, group.groupId) : null,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.s1),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          group.groupName,
                          style: theme.textTheme.titleSmall,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (showStatusException) ...[
                        const SizedBox(width: AppSpacing.s2),
                        StatusBadge(
                          label: status.label(l10n),
                          tone: status.tone,
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            if (canOpen) ...[
              const SizedBox(width: AppSpacing.s2),
              Icon(Icons.chevron_right, color: scheme.onSurfaceVariant),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildLessonsCard(
    BuildContext context,
    ThemeData theme,
    AppLocalizations l10n,
    AppColors colors,
    List<MentorDashboardLesson> lessons,
  ) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.mentorRecentLessons,
            style: theme.textTheme.titleMedium,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: AppSpacing.s3),
          for (var i = 0; i < lessons.length; i++) ...[
            if (i > 0) const Divider(height: AppSpacing.s4),
            _buildLessonRow(context, theme, l10n, colors, lessons[i]),
          ],
        ],
      ),
    );
  }

  Widget _buildLessonRow(
    BuildContext context,
    ThemeData theme,
    AppLocalizations l10n,
    AppColors colors,
    MentorDashboardLesson lesson,
  ) {
    final scheme = theme.colorScheme;
    final unmarked = lesson.presentCount + lesson.absentCount == 0;
    final canOpen = lesson.groupId > 0;
    final topic = lesson.topic?.trim() ?? '';
    final groupName = lesson.groupName.trim();
    // No topic: the group name is the title (a "no topic" placeholder as a title only gets cut).
    final title = topic.isNotEmpty
        ? topic
        : (groupName.isNotEmpty ? groupName : l10n.mentorNoTopic);
    final titleIsPlaceholder = topic.isEmpty && groupName.isEmpty;
    final meta = [
      if (topic.isNotEmpty && groupName.isNotEmpty) groupName,
      if (lesson.lessonDate != null) formatDate(lesson.lessonDate),
    ].join(' · ');

    return InkWell(
      borderRadius: AppRadius.smBorder,
      onTap: canOpen ? () => _openGroup(context, lesson.groupId) : null,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.s1),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: theme.textTheme.titleSmall?.copyWith(
                      color: titleIsPlaceholder
                          ? scheme.onSurfaceVariant
                          : null,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (meta.isNotEmpty) ...[
                    const SizedBox(height: AppSpacing.s1),
                    Text(
                      meta,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.s2),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 120),
              child: unmarked
                  ? Text(
                      l10n.mentorAttendanceNotMarked,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.end,
                    )
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          '${l10n.mentorPresent}: ${lesson.presentCount}',
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: colors.successText,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        Text(
                          '${l10n.mentorAbsent}: ${lesson.absentCount}',
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: colors.errorText,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
            ),
            if (canOpen) ...[
              const SizedBox(width: AppSpacing.s2),
              Icon(Icons.chevron_right, color: scheme.onSurfaceVariant),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildActivitiesCard(
    ThemeData theme,
    AppLocalizations l10n,
    List<FormattedMentorActivity> activities,
  ) {
    final scheme = theme.colorScheme;
    final grouped = <String, List<FormattedMentorActivity>>{};
    for (final item in activities) {
      grouped.putIfAbsent(item.dayLabel, () => []).add(item);
    }

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.mentorActivitiesTitle,
            style: theme.textTheme.titleMedium,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: AppSpacing.s3),
          for (var g = 0; g < grouped.length; g++) ...[
            if (g > 0) const SizedBox(height: AppSpacing.s3),
            if (grouped.keys.elementAt(g).isNotEmpty) ...[
              Text(
                grouped.keys.elementAt(g),
                style: theme.textTheme.labelMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: AppSpacing.s2),
            ],
            for (var i = 0; i < grouped.values.elementAt(g).length; i++) ...[
              if (i > 0) const Divider(height: AppSpacing.s3),
              _buildActivityRow(theme, grouped.values.elementAt(g)[i]),
            ],
          ],
        ],
      ),
    );
  }

  Widget _buildActivityRow(ThemeData theme, FormattedMentorActivity activity) {
    final desc = activity.description;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(activity.title, style: theme.textTheme.titleSmall),
        if (desc != null && desc.isNotEmpty) ...[
          const SizedBox(height: 2),
          Text(
            desc,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ],
    );
  }
}

class _KpiGridSkeleton extends StatelessWidget {
  const _KpiGridSkeleton();

  @override
  Widget build(BuildContext context) {
    return KpiGrid(
      children: const [
        SkeletonBox(height: 84, radius: AppRadius.lg),
        SkeletonBox(height: 84, radius: AppRadius.lg),
        SkeletonBox(height: 84, radius: AppRadius.lg),
        SkeletonBox(height: 84, radius: AppRadius.lg),
      ],
    );
  }
}

class _LinesCardSkeleton extends StatelessWidget {
  const _LinesCardSkeleton();

  @override
  Widget build(BuildContext context) {
    return const AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SkeletonBox(width: 140, height: 18),
          SizedBox(height: AppSpacing.s3),
          SkeletonBox(height: 16),
          SizedBox(height: AppSpacing.s2),
          SkeletonBox(width: 220, height: 14),
          SizedBox(height: AppSpacing.s3),
          SkeletonBox(width: 190, height: 16),
        ],
      ),
    );
  }
}
