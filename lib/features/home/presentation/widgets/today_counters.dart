import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/home/domain/mentor_today.dart';
import 'package:nizom_crm_mobile/features/home/presentation/widgets/today_counter_plate.dart';

/// Three small plates under the header: lessons today, unmarked (an "attention" plate when there
/// are any), active groups. The canvas has a rating here; the API has none (`averageRating` is
/// always null), so the third plate is the groups.
class TodayCounters extends StatelessWidget {
  const TodayCounters({super.key, required this.today});

  final MentorToday today;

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
            label: l10n.todayLessonsCount(today.lessons.length),
          ),
        ),
        const SizedBox(width: AppSpacing.s1h),
        Expanded(
          child: TodayCounterPlate(
            icon: LucideIcons.circleAlert,
            iconFace: colors.warningFill,
            iconEdge: colors.warningEdge,
            iconColor: colors.onWarning,
            label: l10n.todayUnmarkedCount(today.unmarkedCount),
            state: today.unmarkedCount > 0
                ? TileState.attention
                : TileState.normal,
          ),
        ),
        const SizedBox(width: AppSpacing.s1h),
        Expanded(
          child: TodayCounterPlate(
            icon: LucideIcons.users,
            iconFace: colors.successFill,
            iconEdge: colors.successEdge,
            iconColor: colors.onSuccess,
            label: l10n.todayGroupsCount(today.activeGroups),
          ),
        ),
      ],
    );
  }
}
