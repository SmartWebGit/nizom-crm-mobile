import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/features/student/domain/student_schedule.dart';
import 'package:nizom_crm_mobile/features/student/domain/student_upcoming_lesson.dart';
import 'package:nizom_crm_mobile/features/student/presentation/student_day_label.dart';
import 'package:nizom_crm_mobile/features/student/presentation/widgets/student_schedule_lesson_row.dart';
import 'package:nizom_crm_mobile/shared/widgets/fade_slide_in.dart';
import 'package:nizom_crm_mobile/shared/widgets/list_entrance.dart';
import 'package:nizom_crm_mobile/shared/widgets/section_divider.dart';

/// The coming lessons under a divider per day, and a note when some come from the timetable.
class StudentScheduleDays extends StatelessWidget {
  const StudentScheduleDays({
    super.key,
    required this.lessons,
    this.forStaff = false,
  });

  final List<StudentUpcomingLesson> lessons;

  /// See [StudentScheduleLessonRow.forStaff].
  final bool forStaff;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final now = dushanbeNow();
    final days = studentScheduleDays(lessons, now);
    final planned = lessons.any((lesson) => lesson.isPlanned);
    var index = 0;

    return ListEntrance(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final day in days) ...[
            SectionDivider(
              label: [
                studentDayLabel(l10n, day.date, now),
                if (day.date
                        .difference(DateTime(now.year, now.month, now.day))
                        .inDays <
                    2)
                  formatDayMonthShort(l10n, day.date),
              ].join(' · '),
            ),
            const SizedBox(height: AppSpacing.s2),
            for (final entry in day.lessons) ...[
              FadeSlideIn(
                index: index++,
                child: StudentScheduleLessonRow(
                  entry: entry,
                  forStaff: forStaff,
                ),
              ),
              const SizedBox(height: AppSpacing.s1h),
            ],
            const SizedBox(height: AppSpacing.s3),
          ],
          if (planned)
            Text(
              l10n.studentSchedulePlannedNote,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
        ],
      ),
    );
  }
}
