import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/navigation/app_modules.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/profile/domain/student_self_profile.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/providers/user_profile_provider.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/widgets/profile_block_skeleton.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/widgets/profile_kpi_skeleton.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/widgets/student_comments_card.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/widgets/student_details_card.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/widgets/student_groups_card.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/widgets/student_wallet_card.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_icon_square.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_tile.dart';
import 'package:nizom_crm_mobile/shared/widgets/async_block.dart';
import 'package:nizom_crm_mobile/shared/widgets/kpi_grid.dart';
import 'package:nizom_crm_mobile/shared/widgets/metric_card.dart';

/// Signed-in student's self-profile blocks on `/profile`:
/// KPI 2x2 -> Wallet & payments summary -> My groups (current + collapsed past) ->
/// Mentor comments (secondary: 3 + All, hidden when empty) -> Profile & guardians.
///
/// Each block loads on its own: a failed one shows its error with "Retry", the others stay.
class StudentSelfProfileSection extends ConsumerWidget {
  const StudentSelfProfileSection({
    super.key,
    required this.studentId,
    this.headerHasPhone = false,
    this.fallbackEmail,
    this.onChangeEmail,
  });

  final int studentId;
  final bool headerHasPhone;
  final String? fallbackEmail;
  final VoidCallback? onChangeEmail;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final id = studentId;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AsyncBlock<StudentStudySummary>(
          value: ref.watch(studentStudySummaryProvider(id)),
          onRetry: () => ref.invalidate(studentStudySummaryProvider(id)),
          loading: const ProfileKpiSkeleton(),
          data: (summary) {
            final attendanceValue = summary.totalLessons > 0
                ? '${summary.attendanceRatePercent.round()}%'
                : null;
            final gradeValue = summary.averageGrade?.round().toString();

            // "To pay" is shown once, in the wallet card below. Tiles without a value are
            // skipped: a row of "Not specified" cards says nothing to the student.
            return KpiGrid(
              children: [
                MetricCard(
                  label: l10n.studentActiveGroups,
                  value: summary.activeGroupsCount.toString(),
                  icon: LucideIcons.users,
                ),
                if (attendanceValue != null)
                  MetricCard(
                    label: l10n.studentAttendance,
                    value: attendanceValue,
                    icon: LucideIcons.listChecks,
                  ),
                if (gradeValue != null)
                  MetricCard(
                    label: l10n.studentAverageGrade,
                    value: gradeValue,
                    icon: LucideIcons.star,
                  ),
              ],
            );
          },
        ),
        const SizedBox(height: AppSpacing.s4),
        AsyncBlock<
          ({StudentWalletAccount? wallet, StudentPaymentSummary payment})
        >(
          value: ref.watch(studentWalletBlockProvider(id)),
          onRetry: () {
            ref.invalidate(studentWalletAccountProvider(id));
            ref.invalidate(studentPaymentSummaryProvider(id));
          },
          loading: const ProfileBlockSkeleton(lines: 2),
          data: (block) =>
              StudentWalletCard(wallet: block.wallet, payment: block.payment),
        ),
        const SizedBox(height: AppSpacing.s1h),
        // Outside the wallet block: the history loads on its own.
        AppTile(
          title: l10n.walletPaymentsAndHistory,
          leading: AppIconSquare(
            icon: LucideIcons.history,
            background: context.appColors.primarySoft,
            foreground: context.appColors.primaryText,
          ),
          onTap: () => context.push(AppRoutes.studentWallet),
        ),
        const SizedBox(height: AppSpacing.s4),
        AsyncBlock<List<StudentGroupOverviewItem>>(
          value: ref.watch(studentGroupsOverviewProvider(id)),
          onRetry: () => ref.invalidate(studentGroupsOverviewProvider(id)),
          isEmpty: (groups) => groups.isEmpty,
          emptyMessage: l10n.studentNoActiveGroups,
          emptyIcon: LucideIcons.users,
          loading: const ProfileBlockSkeleton(lines: 3),
          data: (groups) => StudentGroupsCard(groups: groups, forSelf: true),
        ),
        const SizedBox(height: AppSpacing.s4),
        AsyncBlock<List<StudentJournalComment>>(
          value: ref.watch(studentCommentsProvider(id)),
          onRetry: () => ref.invalidate(studentCommentsProvider(id)),
          isEmpty: (list) => list.isEmpty,
          isSecondary: true,
          loading: const ProfileBlockSkeleton(lines: 3),
          data: (comments) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              StudentCommentsCard(
                comments: comments,
                onShowAll: () => context.push(AppRoutes.studentComments),
              ),
              const SizedBox(height: AppSpacing.s4),
            ],
          ),
        ),
        AsyncBlock<StudentProfileDetail>(
          value: ref.watch(studentDetailProvider(id)),
          onRetry: () => ref.invalidate(studentDetailProvider(id)),
          loading: const ProfileBlockSkeleton(lines: 4),
          data: (student) => StudentDetailsCard(
            student: student,
            headerHasPhone: headerHasPhone,
            fallbackEmail: fallbackEmail,
            onChangeEmail: onChangeEmail,
          ),
        ),
      ],
    );
  }
}
