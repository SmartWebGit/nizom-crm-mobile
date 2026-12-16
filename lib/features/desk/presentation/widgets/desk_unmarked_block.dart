import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/navigation/app_modules.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/features/home/domain/mentor_day_lessons.dart';
import 'package:nizom_crm_mobile/features/home/presentation/widgets/today_attention_row.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';

/// Past lessons of the branch nobody marked held (the teacher is not paid for them until someone
/// does), newest first. Lessons older than a week only staff may mark, so this block is theirs.
/// A row opens the group's journal; "All unmarked" opens the whole list with its filters.
class DeskUnmarkedBlock extends StatelessWidget {
  const DeskUnmarkedBlock({super.key, required this.unmarked});

  final UnmarkedLessons unmarked;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final notListed = unmarked.total - unmarked.lessons.length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final lesson in unmarked.lessons)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.s1h),
            child: TodayAttentionRow(
              title:
                  '${lesson.groupName} · ${formatDayGroup(l10n, lesson.lessonDate).toLowerCase()}',
              onTap: () => context.push(AppRoutes.groupJournal(lesson.groupId)),
            ),
          ),
        if (notListed > 0)
          Padding(
            padding: const EdgeInsets.only(top: AppSpacing.s1),
            child: AppButton(
              label: l10n.unmarkedAll(unmarked.total),
              variant: AppButtonVariant.outline,
              size: AppButtonSize.medium,
              onPressed: () => context.push(AppRoutes.unmarkedLessons),
            ),
          ),
      ],
    );
  }
}
