import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/network/api_exception_l10n.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/theme/screen_insets.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/features/profile/domain/mentor_week.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/providers/user_profile_provider.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/widgets/schedule_day_section.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_back_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/empty_state.dart';
import 'package:nizom_crm_mobile/shared/widgets/error_state.dart';
import 'package:nizom_crm_mobile/shared/widgets/skeleton.dart';

/// The mentor's week (DESIGN.md, "Расписание недели"): today first, then the days up to Sunday, the
/// passed days at the end. Opened over the whole app, without the bottom bar.
class MentorScheduleScreen extends ConsumerWidget {
  const MentorScheduleScreen({super.key, this.now});

  /// Dushanbe wall clock; tests pass a fixed one.
  final DateTime? now;

  Future<void> _refresh(WidgetRef ref) async {
    try {
      final _ = await ref.refresh(mentorDashboardProvider.future);
    } on Object {
      // The screen shows its own error with "Retry"; the pull gesture just ends.
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final dashboard = ref.watch(mentorDashboardProvider);

    return Scaffold(
      appBar: AppBar(
        leading: const AppBackButton(),
        leadingWidth: AppBackButton.width,
      ),
      body: RefreshIndicator(
        onRefresh: () => _refresh(ref),
        child: ListView(
          padding: context.screenPadding,
          physics: const AlwaysScrollableScrollPhysics(),
          children: dashboard.when(
            skipLoadingOnRefresh: true,
            loading: () => [
              const _Title(),
              const SkeletonTileList(itemCount: 5, avatar: false),
            ],
            error: (error, _) => [
              const _Title(),
              ErrorState(
                message: errorMessage(l10n, error),
                onRetry: () => ref.invalidate(mentorDashboardProvider),
              ),
            ],
            data: (data) => _week(
              context,
              MentorWeek.from(
                data.weeklySchedule,
                now ?? toDushanbe(DateTime.now()),
              ),
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> _week(BuildContext context, MentorWeek week) {
    final l10n = context.l10n;
    if (week.lessonsCount == 0) {
      return [
        const _Title(),
        EmptyState(
          message: l10n.mentorNoSchedule,
          icon: Icons.calendar_today_outlined,
        ),
      ];
    }
    return [
      _Title(subtitle: l10n.scheduleWeekCount(week.lessonsCount)),
      ScheduleDaySection(day: week.today, today: true),
      for (final day in week.upcoming) ScheduleDaySection(day: day),
      if (week.past.isNotEmpty) ...[
        // A heading: a second divider right over the day's own would melt into it.
        Text(l10n.schedulePast, style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: AppSpacing.s3),
        for (final day in week.past) ScheduleDaySection(day: day),
      ],
    ];
  }
}

class _Title extends StatelessWidget {
  const _Title({this.subtitle});

  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.s4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            context.l10n.mentorWeeklySchedule,
            style: theme.textTheme.titleLarge,
          ),
          if (subtitle != null)
            Text(
              subtitle!,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
        ],
      ),
    );
  }
}
