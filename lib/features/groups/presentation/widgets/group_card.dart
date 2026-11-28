import 'package:flutter/material.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/features/groups/domain/group.dart';
import 'package:nizom_crm_mobile/features/groups/domain/group_schedule.dart';
import 'package:nizom_crm_mobile/features/groups/domain/group_status.dart';
import 'package:nizom_crm_mobile/features/groups/presentation/providers/groups_card_stats_provider.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_tile.dart';
import 'package:nizom_crm_mobile/shared/widgets/status_badge.dart';

/// A group in the list, as on the canvas (DESIGN.md, "Мои группы"): a time tile on the left (the
/// next lesson day and its start, blue while the lesson goes on; "done" for a finished course), the
/// name and the schedule, badges (students, this month's attendance, "journal not filled") and the
/// course progress bar with "Week 9 of 16". The group going on now is the "selected" row, one with
/// an unfilled journal the "problem" row. The whole card opens the group.
class GroupCard extends StatelessWidget {
  const GroupCard({
    super.key,
    required this.group,
    required this.onTap,
    this.showMentor = true,
    this.stats,
    this.now,
  });

  final Group group;
  final VoidCallback onTap;

  /// The mentor line is for staff; a mentor's own list does not repeat his name.
  final bool showMentor;

  /// `null`: not asked (not a mentor) or not loaded yet.
  final GroupCardStats? stats;

  /// Dushanbe wall clock; tests pass a fixed one.
  final DateTime? now;

  /// Attendance under this share is amber.
  static const int _lowAttendance = 85;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final colors = context.appColors;
    final schedule = GroupSchedule(group, now ?? toDushanbe(DateTime.now()));
    final done = group.status == GroupStatus.completed;
    final live = !done && schedule.isNow;
    final missing = !done && (stats?.journalMissing ?? false);
    final percent = stats?.attendancePercent;

    final days =
        (group.lessonDays.toList()
              ..sort((a, b) => a.number.compareTo(b.number)))
            .map((d) => d.shortLabel(l10n))
            .join(' · ');
    final endDate = group.endDate;
    final line = [
      if (done && endDate != null)
        l10n.groupsFinishedOn(formatDayMonthShort(l10n, endDate))
      else if (days.isNotEmpty)
        '$days, ${formatTime(group.lessonStartTime)}',
      ?group.classroom?.name,
    ].join(' · ');
    final fallback = group.isCluster
        ? l10n.groupClusterSubgroup
        : group.courseName;
    final muted = theme.textTheme.bodySmall?.copyWith(
      color: scheme.onSurfaceVariant,
    );

    return AppTile.custom(
      onTap: onTap,
      state: missing
          ? TileState.problem
          : live
          ? TileState.selected
          : TileState.normal,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              _TimeTile(
                caption: done
                    ? l10n.groupsDoneTile
                    : live
                    ? l10n.todayBadgeNow.toLowerCase()
                    : schedule.nextDay?.shortLabel(l10n).toLowerCase(),
                time: done ? null : formatTime(group.lessonStartTime),
                live: live,
                done: done,
              ),
              const SizedBox(width: AppSpacing.s2h),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      group.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleSmall,
                    ),
                    if (line.isNotEmpty || fallback != null)
                      Text(
                        line.isNotEmpty ? line : fallback!,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: muted,
                      ),
                    if (showMentor)
                      Text(
                        group.mentor.fullName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: muted,
                      ),
                  ],
                ),
              ),
              Icon(
                Icons.chevron_right_rounded,
                color: scheme.onSurfaceVariant,
                size: 22,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.s2),
          Wrap(
            spacing: AppSpacing.s1h,
            runSpacing: AppSpacing.s1h,
            children: [
              StatusBadge(
                label: l10n.studentsCount(group.currentStudentsCount),
                tone: AppTone.neutral,
              ),
              if (percent != null)
                StatusBadge(
                  label: l10n.groupsAttendanceChip(percent),
                  tone: percent < _lowAttendance
                      ? AppTone.warning
                      : AppTone.success,
                ),
              if (missing)
                StatusBadge(
                  label: l10n.groupsJournalMissing,
                  tone: AppTone.error,
                ),
              if (group.isCluster)
                StatusBadge(
                  label: l10n.groupClusterSubgroup,
                  tone: AppTone.info,
                ),
            ],
          ),
          if (!done && group.totalWeeks > 0) ...[
            const SizedBox(height: AppSpacing.s2),
            Row(
              children: [
                Expanded(
                  child: ClipRRect(
                    borderRadius: AppRadius.smBorder,
                    child: LinearProgressIndicator(
                      value: group.progress,
                      minHeight: AppSpacing.s2,
                      color: colors.primaryFill,
                      backgroundColor: colors.track,
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.s2h),
                Text(
                  l10n.groupWeekOf(group.currentWeek, group.totalWeeks),
                  style: muted,
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

/// 52 x 52 tile: the day (or "now") over the start time; blue with white text while it goes on,
/// grey with a flag for a finished course.
class _TimeTile extends StatelessWidget {
  const _TimeTile({
    required this.caption,
    required this.time,
    required this.live,
    required this.done,
  });

  final String? caption;

  /// `null`: a finished course, a flag stands instead.
  final String? time;
  final bool live;
  final bool done;

  static const double _size = 52;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final theme = Theme.of(context);
    final foreground = live
        ? colors.onSuccess
        : done
        ? theme.colorScheme.onSurfaceVariant
        : colors.primaryText;
    return Container(
      // At least a square; a bigger system text makes it grow instead of cutting the words.
      constraints: const BoxConstraints(minWidth: _size, minHeight: _size),
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s1),
      decoration: BoxDecoration(
        color: live
            ? colors.primaryFill
            : done
            ? colors.secondaryFill
            : colors.primarySoft,
        borderRadius: AppRadius.avatarBorder,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (caption != null)
            Text(
              caption!,
              maxLines: 1,
              style: theme.textTheme.labelSmall?.copyWith(
                color: foreground,
                letterSpacing: 0,
              ),
            ),
          if (time == null)
            Icon(Icons.flag_outlined, size: 18, color: foreground)
          else
            Text(
              time!,
              style: theme.textTheme.titleSmall?.copyWith(
                color: foreground,
                fontWeight: FontWeight.w800,
              ),
            ),
        ],
      ),
    );
  }
}
