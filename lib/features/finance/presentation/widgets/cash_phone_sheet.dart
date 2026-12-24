import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/core/utils/format.dart';
import 'package:nizom_crm_mobile/features/finance/domain/cash_control_issues.dart';
import 'package:nizom_crm_mobile/features/finance/domain/cash_flow_row.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/finance_labels.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/money_link.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/widgets/money_details_sheet.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_sheet.dart';

/// One suspicious number: why it is suspicious, what it was and who changed it, and a row for
/// every student it is written on: the number is put right on their cards.
class CashPhoneSheet extends StatelessWidget {
  const CashPhoneSheet({super.key, required this.phone});

  final SuspiciousPhone phone;

  static Future<void> show(BuildContext context, SuspiciousPhone phone) =>
      showAppSheet<void>(context, builder: (_) => CashPhoneSheet(phone: phone));

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final reason = phone.reason;
    final employee = phone.employeeName;
    final oldPhone = phone.oldPhone;
    final changedBy = phone.changedByName;
    return MoneyDetailsSheet(
      title: formatPhone(phone.phone),
      subtitle: reason?.label(l10n),
      facts: [
        ?reason?.hint(l10n),
        if (employee != null) l10n.cashPhoneEmployee(employee),
        if (oldPhone != null) l10n.cashPhoneWas(formatPhone(oldPhone)),
        if (changedBy != null)
          l10n.cashPhoneChangedBy(changedBy, formatDateTime(phone.changedAt)),
      ],
      links: [
        for (final student in phone.students)
          if (student.studentId case final id?)
            MoneyLink.person(
              l10n,
              CashRecipientType.student,
              id: id,
              name: student.studentName,
              caption: student.isGuardianPhone ? l10n.cashPhoneGuardian : null,
            ),
      ],
    );
  }
}
