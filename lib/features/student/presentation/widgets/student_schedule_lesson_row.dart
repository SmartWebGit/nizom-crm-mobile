import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/navigation/app_modules.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/features/student/domain/student_schedule.dart';
import 'package:nizom_crm_mobile/shared/widgets/lesson_row.dart';
import 'package:nizom_crm_mobile/shared/widgets/status_badge.dart';

/// One coming lesson of the student's schedule, laid out as the mentor's week: the start on the
/// left, the subject or group, "until 13:00 · group · room · teacher". The one going on is the
/// "selected" row with "Now"; one taken from the timetable (not yet in the journal) says so. A
/// tap opens the lesson's group.
class StudentScheduleLessonRow extends StatelessWidget {
  const StudentScheduleLessonRow({super.key, required this.entry});

  final StudentScheduleLesson entry;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final lesson = entry.lesson;
    final details = [
      if (parseTime(lesson.endTime) != null)
        l10n.scheduleUntil(formatTime(lesson.endTime)),
      if (lesson.subjectName != null) lesson.groupName,
      ?lesson.classroomName,
      ?lesson.mentorName,
    ].join(' · ');

    final groupId = lesson.groupId;

    return LessonRow(
      time: formatTime(lesson.startTime),
      title: lesson.title,
      subtitle: details.isEmpty ? null : details,
      live: entry.live,
      onTap: groupId > 0
          ? () => context.push('${AppRoutes.groups}/$groupId')
          : null,
      badge: entry.live
          ? StatusBadge(
              label: l10n.todayBadgeNow,
              tone: AppTone.info,
              solid: true,
            )
          : (lesson.isPlanned
                ? StatusBadge(label: l10n.studentSchedulePlanned)
                : null),
    );
  }
}
