import 'package:flutter/material.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/features/profile/domain/mentor_week.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_tile.dart';
import 'package:nizom_crm_mobile/shared/widgets/status_badge.dart';

/// One lesson of the week, laid out as on Today: the start on the left, the group, "until 15:30 ·
/// room". The one going on is the "selected" row with "Now".
class ScheduleLessonTile extends StatelessWidget {
  const ScheduleLessonTile({super.key, required this.lesson, this.onTap});

  final MentorWeekLesson lesson;
  final VoidCallback? onTap;

  /// As in the rows of Today.
  static const double _timeWidth = 48;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final item = lesson.item;
    final details = [
      if (parseTime(item.endTime) != null)
        l10n.scheduleUntil(formatTime(item.endTime)),
      ?item.classroomName,
    ].join(' · ');

    return AppTile(
      title: item.groupName,
      subtitle: details.isEmpty ? null : details,
      state: lesson.live ? TileState.selected : TileState.normal,
      onTap: onTap,
      showChevron: onTap != null,
      leading: SizedBox(
        width: _timeWidth,
        child: Text(
          formatTime(item.startTime),
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            fontWeight: FontWeight.w800,
            color: lesson.live ? context.appColors.primaryText : null,
          ),
        ),
      ),
      trailing: lesson.live
          ? StatusBadge(
              label: l10n.todayBadgeNow,
              tone: AppTone.info,
              solid: true,
            )
          : null,
    );
  }
}
