import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/theme/app_tones.dart';
import 'package:nizom_crm_mobile/features/payroll_contracts/domain/payroll_contract.dart';
import 'package:nizom_crm_mobile/features/payroll_contracts/presentation/payroll_labels.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_tile.dart';
import 'package:nizom_crm_mobile/shared/widgets/status_badge.dart';

/// One version of a contract: its period, what it pays, and whether it is in force or closed by an
/// approved month. A tap opens it (a closed one explains why it cannot change).
class PayrollContractTile extends StatelessWidget {
  const PayrollContractTile({
    super.key,
    required this.contract,
    required this.onTap,
  });

  final PayrollContract contract;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AppTile(
      title: payrollPeriod(l10n, contract),
      subtitle: payrollSummary(l10n, contract.components),
      subtitleMaxLines: 3,
      state: contract.isCurrent ? TileState.selected : TileState.normal,
      onTap: onTap,
      bottom: contract.isCurrent || contract.isLocked
          ? Wrap(
              spacing: AppSpacing.s1h,
              runSpacing: AppSpacing.s1h,
              children: [
                if (contract.isCurrent)
                  StatusBadge(
                    label: l10n.payrollCurrent,
                    tone: StatusTone.success,
                  ),
                if (contract.isLocked) StatusBadge(label: l10n.payrollLocked),
              ],
            )
          : null,
    );
  }
}
