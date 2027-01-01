import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/auth/auth_session.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/navigation/app_modules.dart';
import 'package:nizom_crm_mobile/core/permissions/role.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/theme/screen_insets.dart';
import 'package:nizom_crm_mobile/features/candidates/presentation/providers/candidates_providers.dart';
import 'package:nizom_crm_mobile/features/candidates/presentation/widgets/desk_candidates_block.dart';
import 'package:nizom_crm_mobile/features/desk/domain/cash_day.dart';
import 'package:nizom_crm_mobile/features/desk/domain/day_attendance.dart';
import 'package:nizom_crm_mobile/features/desk/domain/day_lessons.dart';
import 'package:nizom_crm_mobile/features/desk/domain/debt_row.dart';
import 'package:nizom_crm_mobile/features/desk/domain/upcoming_payment.dart';
import 'package:nizom_crm_mobile/features/desk/presentation/providers/desk_providers.dart';
import 'package:nizom_crm_mobile/features/desk/presentation/widgets/desk_alert_section.dart';
import 'package:nizom_crm_mobile/features/desk/presentation/widgets/desk_attendance_block.dart';
import 'package:nizom_crm_mobile/features/desk/presentation/widgets/desk_attention_block.dart';
import 'package:nizom_crm_mobile/features/desk/presentation/widgets/desk_birthdays_block.dart';
import 'package:nizom_crm_mobile/features/desk/presentation/widgets/desk_cash_alerts.dart';
import 'package:nizom_crm_mobile/features/desk/presentation/widgets/desk_cash_card.dart';
import 'package:nizom_crm_mobile/features/desk/presentation/widgets/desk_debts_block.dart';
import 'package:nizom_crm_mobile/features/desk/presentation/widgets/desk_expiring_block.dart';
import 'package:nizom_crm_mobile/features/desk/presentation/widgets/desk_lessons_block.dart';
import 'package:nizom_crm_mobile/features/desk/presentation/widgets/desk_quick_actions.dart';
import 'package:nizom_crm_mobile/features/desk/presentation/widgets/desk_section.dart';
import 'package:nizom_crm_mobile/features/desk/presentation/widgets/desk_unmarked_block.dart';
import 'package:nizom_crm_mobile/features/desk/presentation/widgets/desk_upcoming_block.dart';
import 'package:nizom_crm_mobile/features/home/domain/mentor_day_lessons.dart';
import 'package:nizom_crm_mobile/features/home/presentation/widgets/today_bell.dart';
import 'package:nizom_crm_mobile/features/home/presentation/widgets/today_header.dart';
import 'package:nizom_crm_mobile/features/notifications/presentation/providers/notifications_provider.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/widgets/profile_block_skeleton.dart';
import 'package:nizom_crm_mobile/features/reports/domain/attention_item.dart';
import 'package:nizom_crm_mobile/features/reports/presentation/providers/reports_providers.dart';
import 'package:nizom_crm_mobile/features/search/presentation/widgets/search_button.dart';
import 'package:nizom_crm_mobile/features/subscription/presentation/providers/subscription_status_provider.dart';
import 'package:nizom_crm_mobile/features/subscription/presentation/widgets/subscription_alert.dart';
import 'package:nizom_crm_mobile/features/unmarked/presentation/providers/unmarked_providers.dart';
import 'package:nizom_crm_mobile/shared/models/paginated_response.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_refresh.dart';
import 'package:nizom_crm_mobile/shared/widgets/async_block.dart';
import 'package:nizom_crm_mobile/shared/widgets/section_divider.dart';
import 'package:nizom_crm_mobile/shared/widgets/section_scroll_host.dart';
import 'package:nizom_crm_mobile/shared/widgets/skeleton_tile_list.dart';

/// The home of the branch's staff, after the web's desks (`home/configs/desk.ts`). On top the
/// quick actions of the role; each block under them is one job done from the phone:
///
/// - both: the till today; past lessons nobody marked held (only staff may mark those older than
///   a week); who owes this month, to ring; then, when there are any, what needs attention,
///   subgroups running out of dates and colleagues' birthdays;
/// - Admin (the front desk): who did not come today, to ring; payments due this week, to remind;
/// - Manager (the head of the branch): today's lessons and which went by without a topic or
///   homework; what the cash control found this month.
///
/// Every block loads on its own and fails on its own; pull to refresh reloads them all.
class StaffHomeView extends ConsumerWidget {
  const StaffHomeView({super.key, required this.user});

  final AuthUser user;

  bool get _frontDesk => user.role == Role.admin;

  Future<void> _refresh(WidgetRef ref) async {
    ref
      ..invalidate(unreadNotificationsCountProvider)
      ..invalidate(subscriptionStatusProvider)
      ..invalidate(unmarkedCountProvider);
    try {
      await Future.wait<Object?>([
        ref.refresh(deskCashProvider.future),
        ref.refresh(deskUnmarkedProvider.future),
        ref.refresh(deskDebtsProvider.future),
        ref.refresh(attentionProvider.future),
        ref.refresh(deskExpiringSubgroupsProvider.future),
        ref.refresh(deskBirthdaysProvider.future),
        if (_frontDesk) ...[
          ref.refresh(deskAttendanceProvider.future),
          ref.refresh(deskNewCandidatesProvider.future),
          ref.refresh(deskUpcomingProvider.future),
        ] else ...[
          ref.refresh(deskLessonsProvider.future),
          ref.refresh(deskCashAlertsProvider.future),
        ],
      ]);
    } on Object {
      // Each block shows its own error with "Retry"; the pull gesture just ends.
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    const gap = SizedBox(height: AppSpacing.s2);
    const sectionGap = SizedBox(height: AppSpacing.s4);
    final unmarked = ref.watch(deskUnmarkedProvider);
    // The front desk's new applications, shown only when there are some: nothing to ring is no
    // block, and an error stays quiet (the list behind "All applications" shows it).
    final newCandidates = _frontDesk
        ? ref.watch(deskNewCandidatesProvider).value
        : null;

    return AppRefresh(
      onRefresh: () => _refresh(ref),
      child: SectionScrollHost(
        path: AppRoutes.home,
        builder: (context, controller) => ListView(
          controller: controller,
          physics: const AlwaysScrollableScrollPhysics(),
          padding: context.screenPadding,
          children: [
            TodayHeader(
              user: user,
              trailing: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SearchButton(),
                  SizedBox(width: AppSpacing.s2),
                  TodayBell(),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.s3),
            const SubscriptionAlert(),
            DeskQuickActions(role: user.role),
            sectionGap,
            AsyncBlock<CashToday>(
              value: ref.watch(deskCashProvider),
              onRetry: () => ref.invalidate(deskCashProvider),
              loading: const ProfileBlockSkeleton(lines: 3),
              data: (cash) => DeskCashCard(cash: cash),
            ),
            if (_frontDesk) ...[
              sectionGap,
              SectionDivider(label: l10n.deskAttendanceSection),
              gap,
              AsyncBlock<DayAttendance>(
                value: ref.watch(deskAttendanceProvider),
                onRetry: () => ref.invalidate(deskAttendanceProvider),
                loading: const SkeletonTileList(),
                data: (attendance) =>
                    DeskAttendanceBlock(attendance: attendance),
              ),
              if (newCandidates != null && newCandidates.data.isNotEmpty) ...[
                sectionGap,
                SectionDivider(label: l10n.deskNewCandidates),
                gap,
                DeskCandidatesBlock(page: newCandidates),
              ],
            ] else ...[
              sectionGap,
              SectionDivider(label: l10n.deskLessonsSection),
              gap,
              AsyncBlock<DayLessons>(
                value: ref.watch(deskLessonsProvider),
                onRetry: () => ref.invalidate(deskLessonsProvider),
                loading: const SkeletonTileList(),
                data: (day) => DeskLessonsBlock(day: day),
              ),
            ],
            DeskAlertSection<UnmarkedLessons>(
              title: l10n.deskUnmarkedSection,
              value: unmarked,
              onRetry: () => ref.invalidate(deskUnmarkedProvider),
              data: (lessons) => lessons.total == 0
                  ? const SizedBox.shrink()
                  : DeskSection(
                      title: l10n.deskUnmarkedSection,
                      child: DeskUnmarkedBlock(unmarked: lessons),
                    ),
            ),
            sectionGap,
            SectionDivider(label: l10n.deskDebtsSection),
            gap,
            AsyncBlock<
              ({DebtSummary summary, PaginatedResponse<DebtRow> page})
            >(
              value: ref.watch(deskDebtsProvider),
              onRetry: () => ref.invalidate(deskDebtsProvider),
              isEmpty: (debts) => debts.page.data.isEmpty,
              emptyMessage: l10n.deskNoDebts,
              emptyIcon: LucideIcons.circleCheck,
              loading: const SkeletonTileList(),
              data: (debts) =>
                  DeskDebtsBlock(summary: debts.summary, page: debts.page),
            ),
            if (_frontDesk) ...[
              sectionGap,
              SectionDivider(label: l10n.deskUpcomingSection),
              gap,
              AsyncBlock<
                ({num totalAmount, PaginatedResponse<UpcomingPayment> page})
              >(
                value: ref.watch(deskUpcomingProvider),
                onRetry: () => ref.invalidate(deskUpcomingProvider),
                isEmpty: (upcoming) => upcoming.page.data.isEmpty,
                emptyMessage: l10n.deskNoUpcoming,
                emptyIcon: LucideIcons.calendarCheck,
                loading: const SkeletonTileList(),
                data: (upcoming) => DeskUpcomingBlock(
                  totalAmount: upcoming.totalAmount,
                  page: upcoming.page,
                ),
              ),
            ],
            // What needs a look now and then: each is there only when it has something to say.
            DeskAttentionBlock(
              shownElsewhere: {
                AttentionItem.lessonsNotHeld,
                if (_frontDesk) AttentionItem.newCandidates,
              },
            ),
            if (!_frontDesk) const DeskCashAlerts(),
            const DeskExpiringBlock(),
            const DeskBirthdaysBlock(),
          ],
        ),
      ),
    );
  }
}
