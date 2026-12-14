import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/utils/format.dart';
import 'package:nizom_crm_mobile/features/salary/domain/payroll_adjustment.dart';
import 'package:nizom_crm_mobile/features/salary/presentation/salary_labels.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_tile.dart';

/// A bonus, a fine, an advance or a carried debt of the record: what, why and the signed sum. A tap
/// asks to delete it when the server allows ([PayrollAdjustment.canDelete]).
class SalaryAdjustmentTile extends StatelessWidget {
  const SalaryAdjustmentTile({
    super.key,
    required this.adjustment,
    required this.onDelete,
  });

  final PayrollAdjustment adjustment;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final type = adjustment.type;
    final subtitle = [
      ?adjustment.reason,
      if (adjustment.sourcePeriod case final period?)
        l10n.salaryAdjustmentFor(period),
      ?adjustment.createdBy,
    ].join(' · ');
    final sum = type.isDeduction ? -adjustment.amount : adjustment.amount;
    return AppTile(
      title: adjustment.title ?? type.label(l10n),
      subtitle: subtitle.isEmpty ? null : subtitle,
      subtitleMaxLines: 3,
      trailing: Text(
        formatTjs(sum),
        style: theme.textTheme.titleSmall?.copyWith(
          color: sum < 0 ? theme.colorScheme.error : null,
        ),
      ),
      onTap: adjustment.canDelete ? onDelete : null,
      showChevron: false,
    );
  }
}
