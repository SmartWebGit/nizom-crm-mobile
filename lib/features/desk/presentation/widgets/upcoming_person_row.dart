import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/navigation/app_modules.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/core/utils/format.dart';
import 'package:nizom_crm_mobile/features/desk/domain/upcoming_payment.dart';
import 'package:nizom_crm_mobile/features/desk/presentation/widgets/desk_person_row.dart';

/// One payment coming up: the student, the group and the due date, the sum and the phone. When the
/// wallet already holds the sum, the caption says so; the phone stays, since one student may have
/// several payments due from the same wallet.
class UpcomingPersonRow extends StatelessWidget {
  const UpcomingPersonRow({super.key, required this.payment});

  final UpcomingPayment payment;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final due = payment.dueDate;
    final when = due == null ? null : formatDayMonthShort(l10n, due);
    final covered = payment.coveredByWallet;
    return DeskPersonRow(
      id: payment.studentId,
      name: payment.fullName,
      caption: [
        payment.groupName,
        if (when != null) l10n.deskDueOn(when),
        if (covered) l10n.deskCoveredByWallet,
      ].join(' · '),
      amount: formatTjs(payment.amount),
      phone: payment.phoneNumber ?? payment.guardianPhone,
      onTap: payment.studentId > 0
          ? () => context.push(AppRoutes.studentCard(payment.studentId))
          : null,
    );
  }
}
