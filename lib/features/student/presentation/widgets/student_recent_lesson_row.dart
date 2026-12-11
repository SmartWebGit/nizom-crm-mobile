import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/enums/attendance_status_label.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/navigation/app_modules.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/utils/format.dart';
import 'package:nizom_crm_mobile/features/student/domain/student_recent_lesson.dart';
import 'package:nizom_crm_mobile/features/student/presentation/student_day_label.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_tile.dart';
import 'package:nizom_crm_mobile/shared/widgets/status_badge.dart';

/// One past lesson under "Homework" on the student's home (and under "My lessons" of a group): the
/// subject or group, the day and the topic, the homework itself, and the student's own mark and
/// grade as badges. On the home a tap opens the lesson's group.
class StudentRecentLessonRow extends StatelessWidget {
  const StudentRecentLessonRow({
    super.key,
    required this.lesson,
    required this.now,
    this.inGroup = false,
  });

  final StudentRecentLesson lesson;

  /// On the group's own screen the group's name only repeats: the day is the title instead, and
  /// the line under it holds just the topic. The homework is labelled there ("Д/З: …"): no
  /// section title says what it is, as "Homework" does on the home.
  final bool inGroup;

  /// Dushanbe wall clock.
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final date = lesson.date;
    final topic = lesson.topic;
    final status = lesson.attendanceStatus;
    final grade = lesson.grade;
    final day = date == null ? null : studentDayLabel(l10n, date, now);
    final title = inGroup ? day ?? lesson.title : lesson.title;
    final head = [
      if (!inGroup && day != null) day,
      if (!inGroup && lesson.subjectName != null) lesson.groupName,
      if (topic != null) l10n.studentLessonTopic(topic),
    ].join(' · ');

    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    final homework = lesson.homework;

    final groupId = lesson.groupId;

    return AppTile.custom(
      onTap: !inGroup && groupId > 0
          ? () => context.push('${AppRoutes.groups}/$groupId')
          : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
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
            homework == null
                ? l10n.studentHomeworkNone
                : inGroup
                ? l10n.journalHomeworkLine(homework)
                : homework,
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
