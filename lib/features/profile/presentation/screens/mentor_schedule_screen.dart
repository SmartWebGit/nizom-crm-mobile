import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/navigation/app_modules.dart';
import 'package:nizom_crm_mobile/core/navigation/close_and_push.dart';
import 'package:nizom_crm_mobile/core/network/api_exception_l10n.dart';
import 'package:nizom_crm_mobile/core/theme/screen_insets.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/features/profile/domain/mentor_week.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/providers/user_profile_provider.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/widgets/mentor_schedule_title.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/widgets/mentor_week_days.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_back_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_refresh.dart';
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
      body: AppRefresh(
        onRefresh: () => _refresh(ref),
        child: ListView(
          padding: context.screenPadding,
          physics: const AlwaysScrollableScrollPhysics(),
          children: dashboard.when(
            skipLoadingOnRefresh: true,
            loading: () => [
              const MentorScheduleTitle(),
              const SkeletonTileList(itemCount: 5, avatar: false),
            ],
            error: (error, _) => [
              const MentorScheduleTitle(),
              ErrorState(
                message: errorMessage(l10n, error),
                onRetry: () => ref.invalidate(mentorDashboardProvider),
              ),
            ],
            data: (data) => _week(
              context,
              MentorWeek.from(data.weeklySchedule, now ?? dushanbeNow()),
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
        const MentorScheduleTitle(),
        EmptyState(message: l10n.mentorNoSchedule, icon: LucideIcons.calendar),
      ];
    }
    return [
      MentorScheduleTitle(subtitle: l10n.scheduleWeekCount(week.lessonsCount)),
      MentorWeekDays(
        week: week,
        // The schedule covers the bar: a group opens in its own section, with the bar.
        onOpenGroup: (id) =>
            closeAndPush(GoRouter.of(context), '${AppRoutes.groups}/$id'),
      ),
    ];
  }
}
