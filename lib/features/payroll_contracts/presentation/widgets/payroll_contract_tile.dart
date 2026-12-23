import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/theme/app_tones.dart';
import 'package:nizom_crm_mobile/features/payroll_contracts/domain/payroll_contract.dart';
import 'package:nizom_crm_mobile/features/payroll_contracts/presentation/payroll_labels.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_icon_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_tile.dart';
import 'package:nizom_crm_mobile/shared/widgets/status_badge.dart';

/// One version of a contract: its period, what it pays, the note, and whether it is in force or
/// closed by an approved month. A tap opens it (a closed one explains why it cannot change), the
/// clock on the right shows who changed it ([onHistory], `null` for those who may not see that).
class PayrollContractTile extends StatelessWidget {
  const PayrollContractTile({
    super.key,
    required this.contract,
    required this.onTap,
    this.onHistory,
  });

  final PayrollContract contract;
  final VoidCallback onTap;
  final VoidCallback? onHistory;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AppTile(
      title: payrollPeriod(l10n, contract),
      subtitle: [
        payrollSummary(l10n, contract.components),
        ?contract.description,
      ].join('\n'),
      subtitleMaxLines: 5,
      state: contract.isCurrent ? TileState.selected : TileState.normal,
      onTap: onTap,
      trailing: onHistory == null
          ? null
          : AppIconButton(
              icon: LucideIcons.history,
              tooltip: l10n.auditTitle,
              onPressed: onHistory,
            ),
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
