import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/enums/attendance_status_label.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/utils/format.dart';
import 'package:nizom_crm_mobile/features/student/domain/student_recent_lesson.dart';
import 'package:nizom_crm_mobile/features/student/presentation/student_day_label.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_tile.dart';
import 'package:nizom_crm_mobile/shared/widgets/status_badge.dart';

/// One past lesson under "Homework" on the student's home (and under "My lessons" of a group): the
/// subject or group, the day and the topic, the homework itself, and the student's own mark and
/// grade as badges.
class StudentRecentLessonRow extends StatelessWidget {
  const StudentRecentLessonRow({
    super.key,
    required this.lesson,
    required this.now,
    this.showGroup = true,
  });

  final StudentRecentLesson lesson;

  /// The group's name next to the day; off on the group's own screen, where it only repeats.
  final bool showGroup;

  /// Dushanbe wall clock.
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final date = lesson.date;
    final topic = lesson.topic;
    final status = lesson.attendanceStatus;
    final grade = lesson.grade;
    final head = [
      if (date != null) studentDayLabel(l10n, date, now),
      if (showGroup && lesson.subjectName != null) lesson.groupName,
      if (topic != null) l10n.studentLessonTopic(topic),
    ].join(' · ');

    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    final homework = lesson.homework;

    return AppTile.custom(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            lesson.title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.titleSmall,
          ),
          if (head.isNotEmpty)
            Text(
              head,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodySmall?.copyWith(color: muted),
            ),
          const SizedBox(height: AppSpacing.s1h),
          Text(
            homework ?? l10n.studentHomeworkNone,
            maxLines: 6,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: homework == null ? muted : null,
            ),
          ),
          if (status != null || grade != null) ...[
            const SizedBox(height: AppSpacing.s2),
            Wrap(
              spacing: AppSpacing.s1h,
              runSpacing: AppSpacing.s1h,
              children: [
                if (status != null)
                  StatusBadge(label: status.label(l10n), tone: status.tone),
                if (grade != null)
                  StatusBadge(
                    label: l10n.studentLessonGrade(formatScore(grade)),
                    tone: StatusTone.info,
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
