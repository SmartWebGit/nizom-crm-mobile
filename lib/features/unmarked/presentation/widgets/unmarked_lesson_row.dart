import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_tones.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/features/home/domain/mentor_day_lessons.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_tile.dart';
import 'package:nizom_crm_mobile/shared/widgets/status_badge.dart';

/// One unmarked lesson: the group, then the day, the teacher (who is not paid for it yet) and the
/// students in its journal; an unplanned lesson says so. While lessons are being picked, a picked
/// one is the "selected" row with a checkbox and no chevron.
class UnmarkedLessonRow extends StatelessWidget {
  const UnmarkedLessonRow({
    super.key,
    required this.lesson,
    required this.onTap,
    this.selecting = false,
    this.picked = false,
  });

  final UnmarkedLesson lesson;

  /// `null` for the made-up row of the first-load skeleton.
  final VoidCallback? onTap;
  final bool selecting;
  final bool picked;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final mentor = lesson.mentorName;
    return AppTile(
      title: lesson.groupName,
      subtitle: [
        formatDayGroup(l10n, lesson.lessonDate),
        ?mentor,
        l10n.studentsCount(lesson.studentsCount),
      ].join(' · '),
      leading: selecting
          ? Icon(picked ? LucideIcons.circleCheck : LucideIcons.circle)
          : null,
      showChevron: !selecting && onTap != null,
      state: picked ? TileState.selected : TileState.normal,
      bottom: lesson.isUnplanned
          ? Align(
              alignment: AlignmentDirectional.centerStart,
              child: StatusBadge(
                label: l10n.journalLessonUnplanned,
                tone: StatusTone.info,
              ),
            )
          : null,
      onTap: onTap,
    );
  }
}
