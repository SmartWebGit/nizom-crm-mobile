import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/auth/auth_controller.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/permissions/app_action.dart';
import 'package:nizom_crm_mobile/core/permissions/permissions.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/salary/domain/payroll_record.dart';
import 'package:nizom_crm_mobile/features/salary/presentation/widgets/salary_adjustments_block.dart';
import 'package:nizom_crm_mobile/features/salary/presentation/widgets/salary_amounts.dart';
import 'package:nizom_crm_mobile/features/salary/presentation/widgets/salary_lines_block.dart';
import 'package:nizom_crm_mobile/features/salary/presentation/widgets/salary_payslip_button.dart';
import 'package:nizom_crm_mobile/features/salary/presentation/widgets/salary_receipt_button.dart';

/// "Расчёт" of a record: how the sum adds up, the lines it came from, what was added by hand, and
/// the papers to send on (the payslip, the online receipt of a paid month).
class SalaryCalculationTab extends ConsumerWidget {
  const SalaryCalculationTab({super.key, required this.record});

  final PayrollRecord record;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final canExport = can(
      ref.watch(currentRoleProvider),
      AppAction.financeSalaryExport,
    );
    const gap = SizedBox(height: AppSpacing.s4);
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.s3),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SalaryAmounts(record: record),
          if (record.lines.isNotEmpty) ...[
            gap,
            SalaryLinesBlock(record: record),
          ],
          gap,
          SalaryAdjustmentsBlock(record: record),
          if (canExport && record.isCalculated) ...[
            gap,
            SalaryPayslipButton(
              label: l10n.salaryPayslip,
              recordId: record.id,
              fileName:
                  'payslip-${record.fullName.replaceAll(RegExp(r'[^\p{L}\p{N}_\- ]', unicode: true), '_')}-${record.period}.pdf',
            ),
          ],
          if (record.receiptCode != null) ...[
            const SizedBox(height: AppSpacing.s2),
            SalaryReceiptButton(recordId: record.id),
          ],
        ],
      ),
    );
  }
}
