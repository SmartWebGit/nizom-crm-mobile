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
  const StudentScheduleLessonRow({
    super.key,
    required this.entry,
    this.forStaff = false,
    this.dayLabel,
  });

  final StudentScheduleLesson entry;

  /// On the student's card the staff open a cluster's group as a whole; the student opens the
  /// subject, a group of their own.
  final bool forStaff;

  /// Optional day prefix (e.g. "Tomorrow") when shown outside a day header.
  final String? dayLabel;

  String? get _location {
    final lesson = entry.lesson;
    final clusterId = lesson.isCluster ? lesson.clusterGroupId : null;
    if (forStaff && clusterId != null) return AppRoutes.clusterGroup(clusterId);
    return lesson.groupId > 0 ? '${AppRoutes.groups}/${lesson.groupId}' : null;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final lesson = entry.lesson;
    final details = [
      ?dayLabel,
      if (parseTime(lesson.endTime) != null)
        l10n.scheduleUntil(formatTime(lesson.endTime)),
      // A subgroup's own name repeats the subject ("Cluster 5 — Math").
      if (lesson.subjectName != null)
        lesson.clusterGroupName ?? lesson.groupName,
      ?lesson.classroomName,
      ?lesson.mentorName,
    ].join(' · ');

    final location = _location;

    return LessonRow(
      time: formatTime(lesson.startTime),
      title: lesson.title,
      subtitle: details.isEmpty ? null : details,
      live: entry.live,
      onTap: location == null ? null : () => context.push(location),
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
