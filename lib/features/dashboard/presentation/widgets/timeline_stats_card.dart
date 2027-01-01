import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_tones.dart';
import 'package:nizom_crm_mobile/core/utils/format.dart';
import 'package:nizom_crm_mobile/features/dashboard/domain/classroom_timeline.dart';
import 'package:nizom_crm_mobile/shared/widgets/kpi_grid.dart';
import 'package:nizom_crm_mobile/shared/widgets/metric_card.dart';

/// The day of the rooms in figures: lessons, rooms free now, occupancy and overlaps (red when any).
class TimelineStatsCard extends StatelessWidget {
  const TimelineStatsCard({super.key, required this.timeline});

  final ClassroomTimeline timeline;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return KpiGrid(
      children: [
        MetricCard(
          label: l10n.dashboardStatLessons,
          value: '${timeline.lessons}',
          note: '${l10n.dashboardStatGroups}: ${timeline.activeGroups}',
          icon: LucideIcons.bookOpen,
          iconTone: AppTone.info,
        ),
        MetricCard(
          label: l10n.dashboardStatFreeRooms,
          value: '${timeline.freeNow} / ${timeline.totalClassrooms}',
          icon: LucideIcons.doorOpen,
          iconTone: AppTone.success,
        ),
        MetricCard(
          label: l10n.dashboardStatOccupancy,
          value: formatPercent(timeline.occupancyPercent),
          icon: LucideIcons.gauge,
          iconTone: AppTone.neutral,
        ),
        MetricCard(
          label: l10n.dashboardStatConflicts,
          value: '${timeline.conflicts}',
          icon: LucideIcons.triangleAlert,
          iconTone: timeline.conflicts > 0 ? AppTone.error : AppTone.neutral,
        ),
      ],
    );
  }
}
