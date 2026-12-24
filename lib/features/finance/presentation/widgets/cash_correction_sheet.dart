import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/features/audit/presentation/show_sheet_with_history.dart';
import 'package:nizom_crm_mobile/features/finance/domain/cash_control.dart';
import 'package:nizom_crm_mobile/features/finance/domain/cash_flow_row.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/finance_labels.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/money_link.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/widgets/money_details_sheet.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/widgets/money_receipt_tile.dart';
import 'package:nizom_crm_mobile/shared/widgets/section_divider.dart';

/// One cancellation, refund, correction or discount: who made it and why, the student, and for a
/// cancellation what was cancelled, with the receipts of both.
class CashCorrectionSheet extends StatelessWidget {
  const CashCorrectionSheet({super.key, required this.correction});

  final CashCorrection correction;

  static Future<void> show(BuildContext context, CashCorrection correction) =>
      showSheetWithHistory(
        context,
        record: (entityType: 'AccountLog', entityId: correction.accountLogId),
        title: _title(context, correction),
        builder: (_) => CashCorrectionSheet(correction: correction),
      );

  static String _title(BuildContext context, CashCorrection correction) =>
      correction.kind?.label(context.l10n) ?? context.l10n.walletOperationOther;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final who = correction.performedByName;
    final studentId = correction.studentId;
    final original = correction.original;
    return MoneyDetailsSheet(
      title: _title(context, correction),
      subtitle: formatDateTime(correction.createdAt),
      amount: correction.amount,
      facts: [if (who != null) l10n.walletCashier(who), ?correction.reason],
      links: [
        if (studentId != null)
          MoneyLink.person(
            l10n,
            CashRecipientType.student,
            id: studentId,
            name: correction.studentName,
          ),
      ],
      more: [
        if (original != null) ...[
          const SizedBox(height: AppSpacing.s4),
          SectionDivider(label: l10n.cashCorrectionOriginal),
          const SizedBox(height: AppSpacing.s2),
          MoneyReceiptTile(
            title: cashEntryTitle(l10n, original),
            subtitle: cashEntryMeta(l10n, original),
            code: original.receiptCode,
          ),
        ],
      ],
      receiptCode: correction.receiptCode,
      hasHistory: true,
    );
  }
}
