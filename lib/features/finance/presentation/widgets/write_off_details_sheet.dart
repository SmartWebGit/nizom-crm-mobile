import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/core/utils/format.dart';
import 'package:nizom_crm_mobile/features/finance/domain/cash_flow_row.dart';
import 'package:nizom_crm_mobile/features/finance/domain/debt_write_off.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/money_link.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/widgets/money_details_sheet.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_sheet.dart';

/// What the journal of forgiven debts is asked to narrow to from a row's sheet.
enum WriteOffNarrowing { student, group }

/// One forgiven month: how much, for which month, why and by whom, the student and the group; in
/// the journal also "Only this student" and "Only this group" (the web does it by a tap on a name).
class WriteOffDetailsSheet extends StatelessWidget {
  const WriteOffDetailsSheet({
    super.key,
    required this.writeOff,
    this.onOwnCard = false,
  });

  final DebtWriteOff writeOff;

  /// Opened on the student's own card: no way to it and no journal to narrow.
  final bool onOwnCard;

  /// Completes with what to narrow the journal to; `null` when the sheet is just closed.
  static Future<WriteOffNarrowing?> show(
    BuildContext context,
    DebtWriteOff writeOff, {
    bool onOwnCard = false,
  }) => showAppSheet<WriteOffNarrowing>(
    context,
    builder: (_) =>
        WriteOffDetailsSheet(writeOff: writeOff, onOwnCard: onOwnCard),
  );

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final month = writeOff.month;
    final year = writeOff.year;
    final exact = writeOff.exactAmount;
    final who = writeOff.performedByName;
    final studentId = onOwnCard ? null : writeOff.studentId;
    final group = MoneyLink.groupOf(
      l10n,
      groupId: writeOff.groupId,
      clusterGroupId: writeOff.clusterGroupId,
      name: writeOff.groupName,
    );
    return MoneyDetailsSheet(
      title: l10n.writeOffDetailsTitle,
      subtitle: formatDateTime(writeOff.writtenOffAt),
      amount: writeOff.amount,
      signed: false,
      facts: [
        if (exact != null && exact != writeOff.amount)
          l10n.moneyExactAmount(formatTjs(exact)),
        if (month != null && year != null)
          l10n.walletForMonth(formatMonthYear(l10n, month, year)),
        writeOff.reason,
        if (who != null) l10n.writeOffBy(who),
      ],
      links: [
        if (studentId != null)
          MoneyLink.person(
            l10n,
            CashRecipientType.student,
            id: studentId,
            name: writeOff.studentName,
          ),
        ?group,
      ],
      actions: [
        if (studentId != null)
          _narrow(
            context,
            l10n.writeOffsOnlyStudent,
            WriteOffNarrowing.student,
          ),
        if (!onOwnCard && group != null)
          _narrow(context, l10n.writeOffsOnlyGroup, WriteOffNarrowing.group),
      ],
    );
  }

  Widget _narrow(BuildContext context, String label, WriteOffNarrowing to) =>
      AppButton(
        label: label,
        icon: LucideIcons.listFilter,
        variant: AppButtonVariant.outline,
        size: AppButtonSize.medium,
        onPressed: () => Navigator.of(context).pop(to),
      );
}
