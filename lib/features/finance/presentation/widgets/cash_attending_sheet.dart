import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/auth/auth_controller.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/permissions/app_action.dart';
import 'package:nizom_crm_mobile/core/permissions/permissions.dart';
import 'package:nizom_crm_mobile/core/subscription/subscription_provider.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/core/utils/format.dart';
import 'package:nizom_crm_mobile/features/finance/domain/cash_control_issues.dart';
import 'package:nizom_crm_mobile/features/finance/domain/cash_flow_row.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/money_link.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/widgets/money_details_sheet.dart';
import 'package:nizom_crm_mobile/features/students/presentation/widgets/student_top_up_sheet.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_sheet.dart';

/// A student who attends without paying: which days, how much is overdue, their card and group,
/// and "Take the payment", what usually comes next.
class CashAttendingSheet extends ConsumerWidget {
  const CashAttendingSheet({super.key, required this.row});

  final AttendingNotPaying row;

  static Future<void> show(BuildContext context, AttendingNotPaying row) async {
    final pays = await showAppSheet<bool>(
      context,
      builder: (_) => CashAttendingSheet(row: row),
    );
    final studentId = row.studentId;
    if (pays != true || studentId == null || !context.mounted) return;
    await StudentTopUpSheet.show(
      context,
      studentId: studentId,
      studentName: row.studentName ?? '',
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final studentId = row.studentId;
    final mayTakeMoney =
        studentId != null &&
        can(
          ref.watch(currentRoleProvider),
          AppAction.financeTransactionsCreate,
        );
    return MoneyDetailsSheet(
      title: l10n.cashAttendingNotPaying,
      subtitle: l10n.cashAttendingCounts(
        row.attendedLessons,
        row.unpaidLessons,
      ),
      facts: [
        if (row.firstUnpaidDate != null && row.lastUnpaidDate != null)
          l10n.cashAttendingPeriod(
            formatDate(row.firstUnpaidDate),
            formatDate(row.lastUnpaidDate),
          ),
        if (row.hasLessonsWithoutBilling) l10n.cashAttendingNoBilling,
        if (row.overdueAmount > 0)
          l10n.cashAttendingOverdue(formatTjs(row.overdueAmount)),
        l10n.cashAttendingWallet(formatTjs(row.walletBalance)),
      ],
      links: [
        if (studentId != null)
          MoneyLink.person(
            l10n,
            CashRecipientType.student,
            id: studentId,
            name: row.studentName,
          ),
        ?MoneyLink.groupOf(
          l10n,
          groupId: row.groupId,
          clusterGroupId: row.clusterGroupId,
          name: row.groupName,
        ),
      ],
      actions: [
        if (mayTakeMoney)
          AppButton(
            label: l10n.topUpTitle,
            icon: LucideIcons.wallet,
            locked: ref.watch(isReadOnlyProvider),
            onPressed: () => Navigator.of(context).pop(true),
          ),
      ],
    );
  }
}
