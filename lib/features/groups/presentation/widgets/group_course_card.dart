import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/auth/auth_controller.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/navigation/app_modules.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/features/groups/domain/group.dart';
import 'package:nizom_crm_mobile/features/groups/domain/student_card_access.dart';
import 'package:nizom_crm_mobile/features/groups/presentation/widgets/group_billing_line.dart';
import 'package:nizom_crm_mobile/features/groups/presentation/widgets/group_upcoming_lessons.dart';
import 'package:nizom_crm_mobile/features/journal/domain/journal_month.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/providers/journal_lessons_provider.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_card.dart';

/// The course card of the group screen (DESIGN.md, "Группа"): "Course progress" as a bar with
/// "Week 9 of 16 · until 20 Jan", the payment period, the upcoming lessons, and the journal button ("Journal · lesson
/// today, 14:00" when there is one today). A student opens it too, read only, as on the web: the
/// server shows a student the whole journal of a group they have not left; a group not started
/// yet has no lessons, so no button ([seesGroupJournal]).
class GroupCourseCard extends ConsumerWidget {
  const GroupCourseCard({super.key, required this.group});

  final Group group;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final colors = context.appColors;
    final caption = theme.textTheme.labelMedium?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );

    final showsJournal = seesGroupJournal(
      ref.watch(currentRoleProvider),
      group,
    );
    final lessons = showsJournal
        ? ref
              .watch(
                journalLessonsProvider((
                  groupId: group.id,
                  period: JournalMonth.currentInDushanbe(),
                )),
              )
              .value
        : null;
    final hasLessonToday =
        lessons?.any((lesson) => isDushanbeToday(lesson.date)) ?? false;

    final endDate = group.endDate;
    final week = endDate == null
        ? l10n.groupWeekOf(group.currentWeek, group.totalWeeks)
        : l10n.groupWeekUntil(
            group.currentWeek,
            group.totalWeeks,
            formatDayMonthShort(l10n, endDate),
          );

    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.s3),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (group.totalWeeks > 0) ...[
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // The title takes its own width, the week the rest: two flexible children
                // would split the line in halves and wrap the week for nothing.
                Text(l10n.groupProgress, style: caption),
                const SizedBox(width: AppSpacing.s2),
                Expanded(
                  child: Text(
                    week,
                    textAlign: TextAlign.end,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.s2),
            ClipRRect(
              borderRadius: AppRadius.smBorder,
              child: LinearProgressIndicator(
                value: group.progress,
                minHeight: AppSpacing.s2h,
                color: colors.primaryFill,
                backgroundColor: colors.track,
              ),
            ),
            const SizedBox(height: AppSpacing.s3),
          ],
          if (group.billingPeriod case final billing?) ...[
            GroupBillingLine(billing: billing),
            const SizedBox(height: AppSpacing.s3),
          ],
          Text(l10n.groupUpcomingLessons, style: caption),
          const SizedBox(height: AppSpacing.s2),
          GroupUpcomingLessons(group: group),
          if (showsJournal) ...[
            const SizedBox(height: AppSpacing.s3),
            AppButton(
              label: hasLessonToday && group.lessonStartTime.isNotEmpty
                  ? l10n.groupJournalToday(group.lessonStartTime)
                  : l10n.journalTitle,
              icon: LucideIcons.bookOpen,
              size: AppButtonSize.medium,
              onPressed: () => context.push(AppRoutes.groupJournal(group.id)),
            ),
          ],
        ],
      ),
    );
  }
}
