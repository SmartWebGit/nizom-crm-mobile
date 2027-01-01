import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/navigation/app_modules.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/features/desk/presentation/providers/desk_providers.dart';
import 'package:nizom_crm_mobile/features/home/domain/mentor_day_lessons.dart';
import 'package:nizom_crm_mobile/features/home/presentation/widgets/today_attention_row.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';

/// Past lessons of the branch nobody marked held (the teacher is not paid for them until someone
/// does), newest first. Caps the Home preview at [deskPreviewRows] rows with date + mentor in the
/// subtitle so dates are never truncated, opens the exact tapped lesson in the journal, and offers
/// "All unmarked" whenever any exist.
class DeskUnmarkedBlock extends StatelessWidget {
  const DeskUnmarkedBlock({super.key, required this.unmarked});

  final UnmarkedLessons unmarked;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final preview = unmarked.lessons.take(deskPreviewRows);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final lesson in preview)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.s1h),
            child: Builder(
              builder: (_) {
                final parts = [
                  if (lesson.lessonDate != null)
                    formatDayGroup(l10n, lesson.lessonDate),
                  ?lesson.mentorName,
                ];
                return TodayAttentionRow(
                  title: lesson.groupName,
                  subtitle: parts.isEmpty ? null : parts.join(' · '),
                  onTap: () => context.push(
                    AppRoutes.groupJournal(
                      lesson.groupId,
                      lessonId: lesson.lessonId,
                      date: lesson.lessonDate,
                    ),
                  ),
                );
              },
            ),
          ),
        if (unmarked.total > 0)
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
