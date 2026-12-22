import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/auth/auth_controller.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/navigation/app_modules.dart';
import 'package:nizom_crm_mobile/core/permissions/app_action.dart';
import 'package:nizom_crm_mobile/core/permissions/permissions.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/theme/screen_insets.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/providers/debt_write_offs_providers.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/widgets/student_debt_write_offs_block.dart';
import 'package:nizom_crm_mobile/features/profile/domain/student_group_overview_item.dart';
import 'package:nizom_crm_mobile/features/profile/domain/student_payment_summary.dart';
import 'package:nizom_crm_mobile/features/profile/domain/student_profile_detail.dart';
import 'package:nizom_crm_mobile/features/profile/domain/student_wallet_account.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/providers/user_profile_provider.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/widgets/profile_block_skeleton.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/widgets/student_groups_card.dart';
import 'package:nizom_crm_mobile/features/sms/presentation/providers/student_sms_providers.dart';
import 'package:nizom_crm_mobile/features/sms/presentation/widgets/student_sms_block.dart';
import 'package:nizom_crm_mobile/features/student/presentation/providers/wallet_history_provider.dart';
import 'package:nizom_crm_mobile/features/student/presentation/widgets/wallet_recent_logs_block.dart';
import 'package:nizom_crm_mobile/features/students/presentation/widgets/staff_student_contacts_card.dart';
import 'package:nizom_crm_mobile/features/students/presentation/widgets/staff_student_header.dart';
import 'package:nizom_crm_mobile/features/students/presentation/widgets/staff_student_money_card.dart';
import 'package:nizom_crm_mobile/features/students/presentation/widgets/staff_student_more_button.dart';
import 'package:nizom_crm_mobile/features/students/presentation/widgets/staff_student_top_up_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_back_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_refresh.dart';
import 'package:nizom_crm_mobile/shared/widgets/async_block.dart';
import 'package:nizom_crm_mobile/shared/widgets/async_value_view.dart';
import 'package:nizom_crm_mobile/shared/widgets/section_divider.dart';
import 'package:nizom_crm_mobile/shared/widgets/skeleton_tile_list.dart';

/// A student's card for the branch's staff (from "Students", a debtor, an absent student): who it
/// is, the numbers to ring (the student's and the parents'), the wallet and what is left to pay
/// with "Accept a payment", the latest operations of the wallet, and the groups with each one's
/// payment. For those who may: the forgiven months above the wallet's operations and the SMS about
/// the student at the end.
class StaffStudentScreen extends ConsumerWidget {
  const StaffStudentScreen({super.key, required this.studentId});

  final int studentId;

  Future<void> _refresh(WidgetRef ref) async {
    ref
      ..invalidate(studentWalletAccountProvider(studentId))
      ..invalidate(studentPaymentSummaryProvider(studentId))
      ..invalidate(studentGroupsOverviewProvider(studentId))
      ..invalidate(walletRecentLogsProvider(studentId))
      ..invalidate(studentDebtWriteOffsProvider(studentId))
      ..invalidate(studentRecentSmsProvider(studentId));
    try {
      final _ = await ref.refresh(studentDetailProvider(studentId).future);
    } on Object {
      // The screen shows the error with "Retry"; the pull gesture just ends.
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    const sectionGap = SizedBox(height: AppSpacing.s4);
    const gap = SizedBox(height: AppSpacing.s2);
    final detail = ref.watch(studentDetailProvider(studentId));
    final student = detail.value;
    final role = ref.watch(currentRoleProvider);

    return Scaffold(
      appBar: AppBar(
        leading: const AppBackButton(),
        leadingWidth: AppBackButton.width,
        title: Text(l10n.staffStudentTitle),
        actions: [
          if (student != null && StaffStudentMoreButton.visibleFor(ref))
            StaffStudentMoreButton(student: student),
        ],
      ),
      body: AsyncValueView<StudentProfileDetail>(
        value: detail,
        onRetry: () => ref.invalidate(studentDetailProvider(studentId)),
        loading: ListView(
          padding: context.screenPadding,
          children: const [
            ProfileBlockSkeleton(lines: 2),
            SizedBox(height: AppSpacing.s4),
            ProfileBlockSkeleton(lines: 3),
          ],
        ),
        data: (student) => AppRefresh(
          onRefresh: () => _refresh(ref),
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: context.screenPadding,
            children: [
              StaffStudentHeader(student: student),
              sectionGap,
              SectionDivider(label: l10n.staffStudentContacts),
              gap,
              StaffStudentContactsCard(student: student),
              sectionGap,
              SectionDivider(label: l10n.staffStudentMoney),
              gap,
              AsyncBlock<
                ({StudentWalletAccount? wallet, StudentPaymentSummary payment})
              >(
                value: ref.watch(studentWalletBlockProvider(studentId)),
                onRetry: () => ref
                  ..invalidate(studentWalletAccountProvider(studentId))
                  ..invalidate(studentPaymentSummaryProvider(studentId)),
                loading: const ProfileBlockSkeleton(lines: 2),
                data: (block) => Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    StaffStudentMoneyCard(
                      wallet: block.wallet,
                      payment: block.payment,
                    ),
                    StaffStudentTopUpButton(
                      studentId: studentId,
                      studentName: student.fullName,
                      wallet: block.wallet,
                      payment: block.payment,
                    ),
                  ],
                ),
              ),
              sectionGap,
              if (can(role, AppAction.debtWriteOffsView))
                StudentDebtWriteOffsBlock(studentId: studentId),
              SectionDivider(label: l10n.walletRecentOperations),
              gap,
              WalletRecentLogsBlock(
                studentId: studentId,
                onShowAll: () =>
                    context.push(AppRoutes.studentWalletHistory(studentId)),
              ),
              sectionGap,
              AsyncBlock<List<StudentGroupOverviewItem>>(
                value: ref.watch(studentGroupsOverviewProvider(studentId)),
                onRetry: () =>
                    ref.invalidate(studentGroupsOverviewProvider(studentId)),
                isEmpty: (groups) => groups.isEmpty,
                emptyMessage: l10n.staffStudentNoGroups,
                emptyIcon: LucideIcons.users,
                loading: const SkeletonTileList(),
                data: (groups) =>
                    StudentGroupsCard(groups: groups, title: l10n.navGroups),
              ),
              if (can(role, AppAction.studentsSmsView)) ...[
                sectionGap,
                SectionDivider(label: l10n.studentSmsTitle),
                gap,
                StudentSmsBlock(studentId: studentId),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
