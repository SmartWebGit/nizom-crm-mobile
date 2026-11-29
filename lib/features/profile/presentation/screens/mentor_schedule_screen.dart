import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:nizom_crm_mobile/core/enums/weekday.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/navigation/app_modules.dart';
import 'package:nizom_crm_mobile/core/navigation/close_and_push.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/profile/domain/mentor_dashboard.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/providers/user_profile_provider.dart';
import 'package:nizom_crm_mobile/l10n/app_localizations.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_card.dart';
import 'package:nizom_crm_mobile/shared/widgets/async_block.dart';
import 'package:nizom_crm_mobile/shared/widgets/skeleton.dart';

/// Weekly teaching schedule grouped by full weekday headings (P1-4, P1-7).
class MentorScheduleScreen extends ConsumerWidget {
  const MentorScheduleScreen({super.key});

  String _shortTime(String raw) {
    final trimmed = raw.trim();
    return trimmed.length >= 5 ? trimmed.substring(0, 5) : trimmed;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final dashboard = ref.watch(mentorDashboardProvider);
    final bottomPadding = MediaQuery.paddingOf(context).bottom + AppSpacing.s4;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.mentorWeeklySchedule)),
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(mentorDashboardProvider);
          await ref.read(mentorDashboardProvider.future);
        },
        child: ListView(
          padding: EdgeInsets.fromLTRB(
            AppSpacing.screenH,
            AppSpacing.s4,
            AppSpacing.screenH,
            bottomPadding,
          ),
          physics: const AlwaysScrollableScrollPhysics(),
          children: [
            AsyncBlock<MentorDashboard>(
              value: dashboard,
              onRetry: () => ref.invalidate(mentorDashboardProvider),
              isEmpty: (data) => data.weeklySchedule.isEmpty,
              emptyMessage: l10n.mentorNoSchedule,
              emptyIcon: Icons.calendar_today_outlined,
              loading: const Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SkeletonBox(height: 120, radius: AppRadius.lg),
                  SizedBox(height: AppSpacing.s4),
                  SkeletonBox(height: 120, radius: AppRadius.lg),
                ],
              ),
              data: (data) {
                final grouped = <Weekday, List<MentorScheduleItem>>{};
                for (final item in data.weeklySchedule) {
                  final day = Weekday.fromNumber(item.dayOfWeek);
                  if (day == null) continue;
                  grouped.putIfAbsent(day, () => []).add(item);
                }
                final sortedDays = grouped.keys.toList()
                  ..sort((a, b) => a.number.compareTo(b.number));

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (var i = 0; i < sortedDays.length; i++) ...[
                      if (i > 0) const SizedBox(height: AppSpacing.s4),
                      _buildDayCard(
                        context,
                        theme,
                        l10n,
                        sortedDays[i],
                        grouped[sortedDays[i]]!
                          ..sort((a, b) => a.startTime.compareTo(b.startTime)),
                      ),
                    ],
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDayCard(
    BuildContext context,
    ThemeData theme,
    AppLocalizations l10n,
    Weekday day,
    List<MentorScheduleItem> items,
  ) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(day.fullLabel(l10n), style: theme.textTheme.titleMedium),
          const SizedBox(height: AppSpacing.s3),
          for (var i = 0; i < items.length; i++) ...[
            if (i > 0) const Divider(height: AppSpacing.s4),
            _buildSlotRow(context, theme, l10n, items[i]),
          ],
        ],
      ),
    );
  }

  Widget _buildSlotRow(
    BuildContext context,
    ThemeData theme,
    AppLocalizations l10n,
    MentorScheduleItem item,
  ) {
    final timeRange =
        '${_shortTime(item.startTime)}–${_shortTime(item.endTime)}';
    final canOpen = item.groupId > 0;
    final meta = [
      timeRange,
      if (item.classroomName != null) item.classroomName!,
    ].join(' · ');

    return InkWell(
      borderRadius: AppRadius.smBorder,
      onTap: canOpen
          ? () => closeAndPush(
              GoRouter.of(context),
              '${AppRoutes.groups}/${item.groupId}',
            )
          : null,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.s1),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.groupName,
                    style: theme.textTheme.titleSmall,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    meta,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            if (canOpen) ...[
              const SizedBox(width: AppSpacing.s2),
              Icon(
                Icons.chevron_right,
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
