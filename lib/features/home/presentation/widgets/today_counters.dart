import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/home/domain/mentor_today.dart';
import 'package:nizom_crm_mobile/features/home/presentation/widgets/today_counter_plate.dart';

/// Three small plates under the header: lessons today, unmarked (an "attention" plate when there
/// are any), active groups. The canvas has a rating here; the API has none (the server dropped
/// the field), so the third plate is the groups. Each plate leads on: the week, the
/// "Needs attention" rows (only when there are any), the groups.
class TodayCounters extends StatelessWidget {
  const TodayCounters({
    super.key,
    required this.today,
    this.onLessonsTap,
    this.onUnmarkedTap,
    this.onGroupsTap,
  });

  final MentorToday today;
  final VoidCallback? onLessonsTap;
  final VoidCallback? onUnmarkedTap;
  final VoidCallback? onGroupsTap;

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
              label: l10n.todayLessonsCount(today.lessons.length),
              onTap: onLessonsTap,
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
              // Scrolls to the rows, so only when they are drawn.
              onTap: today.hasAttentionRows ? onUnmarkedTap : null,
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
              onTap: onGroupsTap,
            ),
          ),
        ],
      ),
    );
  }
}
