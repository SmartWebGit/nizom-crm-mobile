import 'package:flutter/material.dart';
import 'package:nizom_crm_mobile/core/enums/weekday.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/features/groups/domain/group.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_tile.dart';
import 'package:nizom_crm_mobile/shared/widgets/status_badge.dart';

import 'group_status_badge.dart';

/// A group in the list, as on the canvas (DESIGN.md, "Мои группы"): a time tile on the left (the
/// next lesson day and its start, blue when the lesson is going on now), the name and the
/// schedule, badges (students, status) and the course progress bar with "Неделя 9 из 16". The
/// group going on now is the "selected" row. The whole card opens the group.
class GroupCard extends StatelessWidget {
  const GroupCard({
    super.key,
    required this.group,
    required this.onTap,
    this.showMentor = true,
    this.now,
  });

  final Group group;
  final VoidCallback onTap;

  /// The mentor line is for staff; a mentor's own list does not repeat his name.
  final bool showMentor;

  /// Dushanbe wall clock; tests pass a fixed one.
  final DateTime? now;

  bool _isNow(DateTime clock) {
    final today = Weekday.values.firstWhere((d) => d.number == clock.weekday);
    if (!group.lessonDays.contains(today)) return false;
    final start = parseTime(group.lessonStartTime);
    final end = parseTime(group.lessonEndTime);
    if (start == null || end == null) return false;
    final minutes = clock.hour * 60 + clock.minute;
    return minutes >= start.hour * 60 + start.minute &&
        minutes < end.hour * 60 + end.minute;
  }

  /// The day shown in the time tile: today if it is a lesson day, else the next lesson day.
  Weekday? _nextDay(DateTime clock) {
    if (group.lessonDays.isEmpty) return null;
    for (var shift = 0; shift < 7; shift++) {
      final number = (clock.weekday - 1 + shift) % 7 + 1;
      final day = Weekday.values.firstWhere((d) => d.number == number);
      if (group.lessonDays.contains(day)) return day;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final colors = context.appColors;
    final clock = now ?? toDushanbe(DateTime.now());
    final live = _isNow(clock);
    final day = _nextDay(clock);

    final days =
        (group.lessonDays.toList()
              ..sort((a, b) => a.number.compareTo(b.number)))
            .map((d) => d.shortLabel(l10n))
            .join(' · ');
    final schedule = [
      if (days.isNotEmpty) '$days, ${formatTime(group.lessonStartTime)}',
      ?group.classroom?.name,
    ].join(' · ');
    final subtitle = group.isCluster
        ? l10n.groupClusterSubgroup
        : group.courseName;

    return AppTile.custom(
      onTap: onTap,
      state: live ? TileState.selected : TileState.normal,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              _TimeTile(
                caption: live
                    ? l10n.todayBadgeNow.toLowerCase()
                    : day?.shortLabel(l10n).toLowerCase(),
                time: formatTime(group.lessonStartTime),
                live: live,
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
                    Text(
                      [
                        if (schedule.isNotEmpty) schedule,
                        if (schedule.isEmpty && subtitle != null) subtitle,
                      ].join(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                    if (showMentor)
                      Text(
                        group.mentor.fullName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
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
          const SizedBox(height: AppSpacing.s2h),
          Wrap(
            spacing: AppSpacing.s1h,
            runSpacing: AppSpacing.s1h,
            children: [
              StatusBadge(
                label: l10n.studentsCount(group.currentStudentsCount),
                tone: AppTone.neutral,
              ),
              GroupStatusBadge(status: group.status),
            ],
          ),
          if (group.totalWeeks > 0) ...[
            const SizedBox(height: AppSpacing.s2h),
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
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

/// 52 x 52 tile: the day (or "now") over the start time; blue with white text while it goes on.
class _TimeTile extends StatelessWidget {
  const _TimeTile({
    required this.caption,
    required this.time,
    required this.live,
  });

  final String? caption;
  final String time;
  final bool live;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;
    final foreground = live ? colors.onSuccess : colors.primaryText;
    return Container(
      width: 52,
      height: 52,
      decoration: BoxDecoration(
        color: live ? colors.primaryFill : colors.primarySoft,
        borderRadius: AppRadius.avatarBorder,
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (caption != null)
            Text(
              caption!,
              maxLines: 1,
              style: textTheme.labelSmall?.copyWith(
                color: foreground,
                letterSpacing: 0,
              ),
            ),
          Text(
            time,
            style: textTheme.titleSmall?.copyWith(
              color: foreground,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}
