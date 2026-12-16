import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/desk/domain/day_lessons.dart';
import 'package:nizom_crm_mobile/features/home/presentation/widgets/today_counter_plate.dart';

/// The day's lessons in three plates: how many, filled, and gone by without a topic or homework.
class DayLessonsCounters extends StatelessWidget {
  const DayLessonsCounters({super.key, required this.summary});

  final DayLessonsSummary summary;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.appColors;
    return Row(
      children: [
        Expanded(
          child: TodayCounterPlate(
            icon: LucideIcons.calendarRange,
            iconFace: colors.primaryFill,
            iconEdge: colors.primaryEdge,
            iconColor: colors.onSuccess,
            label: l10n.todayLessonsCount(summary.totalLessons),
          ),
        ),
        const SizedBox(width: AppSpacing.s1h),
        Expanded(
          child: TodayCounterPlate(
            icon: LucideIcons.circleCheck,
            iconFace: colors.successFill,
            iconEdge: colors.successEdge,
            iconColor: colors.onSuccess,
            label: l10n.dashboardLessonsFilled(summary.filledCount),
          ),
        ),
        const SizedBox(width: AppSpacing.s1h),
        Expanded(
          child: TodayCounterPlate(
            icon: LucideIcons.circleAlert,
            iconFace: colors.warningFill,
            iconEdge: colors.warningEdge,
            iconColor: colors.onWarning,
            label: l10n.deskLessonsWithGaps(summary.gaps),
            state: summary.gaps > 0 ? TileState.attention : TileState.normal,
          ),
        ),
      ],
    );
  }
}
