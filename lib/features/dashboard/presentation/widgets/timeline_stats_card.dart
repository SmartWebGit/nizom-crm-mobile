import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/utils/format.dart';
import 'package:nizom_crm_mobile/features/dashboard/domain/classroom_timeline.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/widgets/finance_line.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_card.dart';

/// The day of the rooms in figures: lessons, rooms free now, groups, overlaps (red when any) and
/// how full the rooms are.
class TimelineStatsCard extends StatelessWidget {
  const TimelineStatsCard({super.key, required this.timeline});

  final ClassroomTimeline timeline;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AppCard(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.s3,
        vertical: AppSpacing.s2,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          FinanceLine(
            label: l10n.dashboardStatLessons,
            value: '${timeline.lessons}',
          ),
          FinanceLine(
            label: l10n.dashboardStatFreeRooms,
            value: '${timeline.freeNow} / ${timeline.totalClassrooms}',
          ),
          FinanceLine(
            label: l10n.dashboardStatGroups,
            value: '${timeline.activeGroups}',
          ),
          FinanceLine(
            label: l10n.dashboardStatOccupancy,
            value: '${formatScore(timeline.occupancyPercent)} %',
          ),
          FinanceLine(
            label: l10n.dashboardStatConflicts,
            value: '${timeline.conflicts}',
            strong: timeline.conflicts > 0,
            color: timeline.conflicts > 0 ? context.appColors.errorText : null,
          ),
        ],
      ),
    );
  }
}
