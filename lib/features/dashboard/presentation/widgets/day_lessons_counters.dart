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
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: TodayCounterPlate(
              icon: LucideIcons.calendarRange,
              iconFace: colors.primaryFill,
              iconEdge: colors.primaryEdge,
              iconColor: colors.onSuccess,
              value: '${summary.totalLessons}',
              label: l10n.deskLessonsTotalLabel,
            ),
          ),
          const SizedBox(width: AppSpacing.s1h),
          Expanded(
            child: TodayCounterPlate(
              icon: LucideIcons.circleCheck,
              iconFace: colors.successFill,
              iconEdge: colors.successEdge,
              iconColor: colors.onSuccess,
              value: '${summary.filledCount}',
              label: l10n.deskLessonFilled,
            ),
          ),
          const SizedBox(width: AppSpacing.s1h),
          Expanded(
            child: TodayCounterPlate(
              icon: LucideIcons.circleAlert,
              iconFace: colors.warningFill,
              iconEdge: colors.warningEdge,
              iconColor: colors.onWarning,
              value: '${summary.gaps}',
              label: l10n.deskLessonsGapsLabel,
              state: summary.gaps > 0 ? TileState.attention : TileState.normal,
            ),
          ),
        ],
      ),
    );
  }
}
