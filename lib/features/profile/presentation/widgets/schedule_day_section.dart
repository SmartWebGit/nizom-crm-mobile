import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/navigation/app_modules.dart';
import 'package:nizom_crm_mobile/core/navigation/close_and_push.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/features/profile/domain/mentor_week.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/widgets/schedule_lesson_tile.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_card.dart';
import 'package:nizom_crm_mobile/shared/widgets/section_divider.dart';

/// One day of the week: "Monday · 23 Nov" ("Today · 23 Nov") and its lessons. A lesson opens its
/// group.
class ScheduleDaySection extends StatelessWidget {
  const ScheduleDaySection({super.key, required this.day, this.today = false});

  final MentorWeekDay day;
  final bool today;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final name = today ? l10n.dateToday : day.weekday.fullLabel(l10n);
    final date = formatDayMonthShort(l10n, day.date);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionDivider(label: '$name · $date'),
        const SizedBox(height: AppSpacing.s2),
        if (day.lessons.isEmpty)
          AppCard(
            padding: const EdgeInsets.all(AppSpacing.s3),
            child: Text(
              l10n.todayNoLessons,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        for (final (index, lesson) in day.lessons.indexed) ...[
          if (index > 0) const SizedBox(height: AppSpacing.s1h),
          ScheduleLessonTile(
            lesson: lesson,
            onTap: lesson.item.groupId > 0
                ? () => closeAndPush(
                    GoRouter.of(context),
                    '${AppRoutes.groups}/${lesson.item.groupId}',
                  )
                : null,
          ),
        ],
        const SizedBox(height: AppSpacing.s4),
      ],
    );
  }
}
