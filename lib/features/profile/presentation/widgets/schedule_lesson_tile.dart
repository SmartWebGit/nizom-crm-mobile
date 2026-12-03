import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/features/profile/domain/mentor_week.dart';
import 'package:nizom_crm_mobile/shared/widgets/lesson_row.dart';
import 'package:nizom_crm_mobile/shared/widgets/status_badge.dart';

/// One lesson of the week, laid out as on Today: the start on the left, the group, "until 15:30 ·
/// room". The one going on is the "selected" row with "Now".
class ScheduleLessonTile extends StatelessWidget {
  const ScheduleLessonTile({super.key, required this.lesson, this.onTap});

  final MentorWeekLesson lesson;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final item = lesson.item;
    final details = [
      if (parseTime(item.endTime) != null)
        l10n.scheduleUntil(formatTime(item.endTime)),
      ?item.classroomName,
    ].join(' · ');

    return LessonRow(
      time: formatTime(item.startTime),
      title: item.groupName,
      subtitle: details.isEmpty ? null : details,
      live: lesson.live,
      onTap: onTap,
      showChevron: onTap != null,
      badge: lesson.live
          ? StatusBadge(
              label: l10n.todayBadgeNow,
              tone: AppTone.info,
              solid: true,
            )
          : null,
    );
  }
}
