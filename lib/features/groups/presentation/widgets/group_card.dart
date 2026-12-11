import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/enums/group_status.dart';
import 'package:nizom_crm_mobile/core/enums/group_status_label.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/features/groups/domain/group.dart';
import 'package:nizom_crm_mobile/features/groups/domain/group_card_stats.dart';
import 'package:nizom_crm_mobile/features/groups/presentation/widgets/group_time_tile.dart';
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
    this.member = false,
    this.stats,
    this.now,
  });

  final Group group;
  final VoidCallback onTap;

  /// The mentor line is for staff; a mentor's own list does not repeat his name.
  final bool showMentor;

  /// Seen by a student of the group: a group not started yet says so with a badge.
  final bool member;

  /// `null`: not asked (not a mentor) or not loaded yet.
  final GroupCardStats? stats;

  /// Dushanbe wall clock; tests pass a fixed one.
  final DateTime? now;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final colors = context.appColors;
    final status = GroupCardStatus.of(
      group,
      now: now ?? dushanbeNow(),
      stats: stats,
    );
    final done = status.done;
    final live = status.live;
    final percent = status.attendancePercent;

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

    final subtitle = [
      if (line.isNotEmpty) line else ?fallback,
      if (showMentor) group.mentor.fullName,
    ].join('\n');

    return AppTile(
      onTap: onTap,
      state: status.journalMissing
          ? TileState.problem
          : live
          ? TileState.selected
          : TileState.normal,
      leading: GroupTimeTile(
        caption: done
            ? l10n.groupsDoneTile
            : live
            ? l10n.todayBadgeNow.toLowerCase()
            : status.nextDay?.shortLabel(l10n).toLowerCase(),
        time: done ? null : formatTime(group.lessonStartTime),
        live: live,
        done: done,
      ),
      title: group.name,
      subtitle: subtitle.isEmpty ? null : subtitle,
      // The schedule may take two lines, the mentor one more.
      subtitleMaxLines: 3,
      // A card always opens its group.
      showChevron: true,
      bottom: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            spacing: AppSpacing.s1h,
            runSpacing: AppSpacing.s1h,
            children: [
              StatusBadge(
                label: l10n.studentsCount(group.currentStudentsCount),
              ),
              if (percent != null)
                StatusBadge(
                  label: l10n.groupsAttendanceChip(percent),
                  tone: status.lowAttendance
                      ? AppTone.warning
                      : AppTone.success,
                ),
              if (status.journalMissing)
                StatusBadge(
                  label: l10n.groupsJournalMissing,
                  tone: AppTone.error,
                ),
              if (member && group.status == GroupStatus.inactive)
                StatusBadge(
                  label: GroupStatus.inactive.memberLabel(l10n),
                  tone: GroupStatus.inactive.memberTone,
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
