import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/theme/screen_insets.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/features/dashboard/domain/classroom_timeline.dart';
import 'package:nizom_crm_mobile/features/dashboard/presentation/providers/dashboard_providers.dart';
import 'package:nizom_crm_mobile/features/dashboard/presentation/widgets/classroom_day_block.dart';
import 'package:nizom_crm_mobile/features/dashboard/presentation/widgets/dashboard_day_header.dart';
import 'package:nizom_crm_mobile/features/dashboard/presentation/widgets/timeline_stats_card.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_back_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_refresh.dart';
import 'package:nizom_crm_mobile/shared/widgets/async_block.dart';
import 'package:nizom_crm_mobile/shared/widgets/empty_state.dart';
import 'package:nizom_crm_mobile/shared/widgets/filter_chip_key.dart';
import 'package:nizom_crm_mobile/shared/widgets/skeleton_tile_list.dart';

/// "Rooms of the day" (web `/dashboard/schedule`): the web's rooms × time grid as a list a phone
/// can read — the day's figures, then each room with its lessons by time and the overlaps marked.
class DashboardScheduleScreen extends ConsumerStatefulWidget {
  const DashboardScheduleScreen({super.key});

  @override
  ConsumerState<DashboardScheduleScreen> createState() =>
      _DashboardScheduleScreenState();
}

class _DashboardScheduleScreenState
    extends ConsumerState<DashboardScheduleScreen> {
  bool _conflictsOnly = false;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Scaffold(
      appBar: AppBar(
        leading: const AppBackButton(),
        leadingWidth: AppBackButton.width,
        title: Text(l10n.dashboardScheduleTitle),
      ),
      body: AppRefresh(
        onRefresh: () => ref.refresh(classroomTimelineProvider.future),
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: context.screenPadding,
          children: [
            DashboardDayHeader(day: scheduleDayProvider),
            const SizedBox(height: AppSpacing.s3),
            AsyncBlock<ClassroomTimeline>(
              value: ref.watch(classroomTimelineProvider),
              onRetry: () => ref.invalidate(classroomTimelineProvider),
              isEmpty: (timeline) => timeline.classrooms.isEmpty,
              emptyMessage: l10n.dashboardNoRooms,
              emptyIcon: LucideIcons.school,
              loading: const SkeletonTileList(avatar: false),
              data: (timeline) {
                final isToday = isDushanbeToday(ref.watch(scheduleDayProvider));
                final showConflictFilter =
                    timeline.conflicts > 0 || _conflictsOnly;
                final rooms = _conflictsOnly
                    ? [
                        for (final room in timeline.classrooms)
                          if (room.lessons.any((l) => l.isConflict)) room,
                      ]
                    : timeline.classrooms;
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TimelineStatsCard(timeline: timeline),
                    if (showConflictFilter) ...[
                      const SizedBox(height: AppSpacing.s3),
                      Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: FilterChipKey(
                          label: l10n.dashboardConflictsOnly,
                          icon: _conflictsOnly
                              ? LucideIcons.check
                              : LucideIcons.triangleAlert,
                          active: _conflictsOnly,
                          semanticLabel: l10n.dashboardConflictsOnly,
                          onTap: () =>
                              setState(() => _conflictsOnly = !_conflictsOnly),
                        ),
                      ),
                    ],
                    if (_conflictsOnly && rooms.isEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: AppSpacing.s4),
                        child: EmptyState(
                          message: l10n.dashboardNoConflicts,
                          icon: LucideIcons.checkCheck,
                          framed: false,
                        ),
                      )
                    else
                      for (final classroom in rooms)
                        ClassroomDayBlock(
                          classroom: classroom,
                          isToday: isToday,
                        ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
