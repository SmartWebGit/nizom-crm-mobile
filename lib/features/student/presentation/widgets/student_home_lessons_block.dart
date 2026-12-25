import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/student/domain/student_schedule.dart';
import 'package:nizom_crm_mobile/features/student/domain/student_upcoming_lesson.dart';
import 'package:nizom_crm_mobile/features/student/presentation/student_day_label.dart';
import 'package:nizom_crm_mobile/features/student/presentation/widgets/student_next_lesson_card.dart';
import 'package:nizom_crm_mobile/features/student/presentation/widgets/student_schedule_lesson_row.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/block_empty_card.dart';

/// The student home's lesson section: the current or next lesson card with a live countdown, plus
/// up to 3 following lessons with a link to the full schedule.
class StudentHomeLessonsBlock extends StatelessWidget {
  const StudentHomeLessonsBlock({
    super.key,
    required this.lessons,
    required this.now,
    required this.onOpenSchedule,
    required this.onOpenGroup,
  });

  final List<StudentUpcomingLesson> lessons;

  /// Dushanbe wall clock.
  final DateTime now;
  final VoidCallback onOpenSchedule;
  final void Function(int groupId) onOpenGroup;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final pick = studentHomeUpcoming(lessons, now);
    if (pick == null) {
      return BlockEmptyCard(
        message: l10n.studentNoUpcomingLessons,
        icon: LucideIcons.calendar,
      );
    }

    final focusGroupId = pick.focus.lesson.groupId;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        StudentNextLessonCard(
          entry: pick.focus,
          now: now,
          onOpenSchedule: onOpenSchedule,
          onOpenGroup: focusGroupId > 0
              ? () => onOpenGroup(focusGroupId)
              : null,
        ),
        if (pick.following.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.s3),
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n.studentUpcomingTitle,
                  style: theme.textTheme.titleSmall,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: AppSpacing.s2),
              AppButton(
                label: l10n.showAll,
                variant: AppButtonVariant.text,
                size: AppButtonSize.small,
                expanded: false,
                onPressed: onOpenSchedule,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.s1h),
          for (final entry in pick.following)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.s1h),
              child: StudentScheduleLessonRow(
                entry: entry,
                dayLabel: entry.lesson.date == null
                    ? null
                    : studentDayLabel(l10n, entry.lesson.date!, now),
              ),
            ),
        ],
      ],
    );
  }
}
