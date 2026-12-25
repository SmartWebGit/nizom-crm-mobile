import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/home/presentation/widgets/today_live_badge.dart';
import 'package:nizom_crm_mobile/features/student/domain/student_schedule.dart';
import 'package:nizom_crm_mobile/features/student/presentation/student_day_label.dart';
import 'package:nizom_crm_mobile/shared/widgets/edge_pressable.dart';

/// The student's lesson going on now (or the next one), drawn like the mentor's hero card on
/// "Today": "Next lesson · Tomorrow", the time on the right, the subject or group large, the room
/// and the teacher, and a white button that opens the lesson's group (as the mentor's opens the
/// journal), or the whole schedule when the lesson names no group.
class StudentNextLessonCard extends StatelessWidget {
  const StudentNextLessonCard({
    super.key,
    required this.entry,
    required this.now,
    required this.onOpenSchedule,
    this.onOpenGroup,
  });

  final StudentScheduleLesson entry;

  /// Dushanbe wall clock.
  final DateTime now;
  final VoidCallback onOpenSchedule;

  /// Opens the lesson's group; `null` without one, then the button opens the schedule.
  final VoidCallback? onOpenGroup;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;
    final onFace = colors.onSuccess;
    final lesson = entry.lesson;
    final date = lesson.date;
    final range = lessonTimeRange(lesson.startTime, lesson.endTime);
    final day = date == null ? null : studentDayLabel(l10n, date, now);
    final sameDay =
        date != null &&
        date.year == now.year &&
        date.month == now.month &&
        date.day == now.day;
    final left = entry.live ? entry.minutesToEnd(now) : null;
    final until = !entry.live && sameDay ? entry.minutesToStart(now) : null;
    final String badgeText;
    if (entry.live) {
      badgeText = left != null ? l10n.todayLiveLeft(left) : l10n.todayBadgeNow;
    } else if (until != null) {
      final inText = until < 60
          ? l10n.todayStartsIn(until)
          : l10n.todayStartsInHours(until ~/ 60, until % 60);
      badgeText = '${l10n.studentNextLesson} · $inText';
    } else {
      badgeText = [l10n.studentNextLesson, ?day].join(' · ');
    }
    final openGroup = onOpenGroup;
    final details = [
      if (lesson.subjectName != null) lesson.groupName,
      ?lesson.classroomName,
      ?lesson.mentorName,
    ].join(' · ');

    return EdgePressable(
      onTap: null,
      face: colors.primaryFill,
      edge: colors.primaryEdge,
      borderRadius: AppRadius.lgBorder,
      edgeHeight: 4,
      semanticsButton: false,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.s3),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: TodayLiveBadge(text: badgeText, live: entry.live),
                  ),
                ),
                if (range != null) ...[
                  const SizedBox(width: AppSpacing.s2),
                  Text(
                    range,
                    style: textTheme.bodyMedium?.copyWith(
                      color: onFace,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ],
            ),
            const SizedBox(height: AppSpacing.s2h),
            Text(
              lesson.title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: textTheme.headlineSmall?.copyWith(color: onFace),
            ),
            if (details.isNotEmpty)
              Text(
                details,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: textTheme.bodySmall?.copyWith(color: onFace),
              ),
            const SizedBox(height: AppSpacing.s3),
            EdgePressable(
              onTap: openGroup ?? onOpenSchedule,
              face: colors.card,
              edge: colors.secondaryEdge,
              edgeHeight: AppSizes.edge,
              child: SizedBox(
                height: AppSizes.buttonMedium,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      openGroup == null
                          ? LucideIcons.calendarDays
                          : LucideIcons.users,
                      color: colors.primaryText,
                      size: 20,
                    ),
                    const SizedBox(width: AppSpacing.s2),
                    Flexible(
                      child: Text(
                        openGroup == null
                            ? l10n.studentOpenSchedule
                            : l10n.studentOpenGroup,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.labelLarge?.copyWith(
                          color: colors.primaryText,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
