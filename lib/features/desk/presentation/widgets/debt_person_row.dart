import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/navigation/app_modules.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/core/utils/format.dart';
import 'package:nizom_crm_mobile/features/desk/domain/debt_row.dart';
import 'package:nizom_crm_mobile/features/desk/presentation/widgets/desk_person_row.dart';

/// One debt: the student, the group and since when it is due, what is left to pay and the phone
/// (the student's, else a parent's). An overdue debt is a "problem" row.
class DebtPersonRow extends StatelessWidget {
  const DebtPersonRow({super.key, required this.row});

  final DebtRow row;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final due = row.dueDate;
    final exact = row.exactBalance;
    final caption = due == null
        ? row.groupName
        : l10n.deskDueSince(row.groupName, formatDayMonthShort(l10n, due));
    return DeskPersonRow(
      id: row.studentId,
      name: row.studentName,
      caption: exact == null || exact == row.balance
          ? caption
          : '$caption · ${l10n.moneyExactAmount(formatTjs(exact))}',
      amount: formatTjs(row.balance),
      phone: row.phoneNumber ?? row.guardianPhone,
      alert: row.isOverdue,
      onTap: row.studentId > 0
          ? () => context.push(AppRoutes.studentCard(row.studentId))
          : null,
    );
  }
}
