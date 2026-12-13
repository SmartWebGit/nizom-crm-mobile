import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/features/finance/domain/finance_period.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/finance_labels.dart';
import 'package:nizom_crm_mobile/shared/widgets/filter_option_chip.dart';

/// The period of a money screen: today, yesterday, this or last month. Without [allTime] a period
/// is always chosen (picking the chosen one again keeps it); with it, unpicking means all time.
class FinancePeriodChip extends StatelessWidget {
  const FinancePeriodChip({
    super.key,
    required this.value,
    required this.onChanged,
    this.allTime = false,
  });

  final FinancePeriod? value;
  final ValueChanged<FinancePeriod?> onChanged;
  final bool allTime;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return FilterOptionChip<FinancePeriod>(
      title: allTime ? l10n.periodAllTime : l10n.periodTitle,
      value: value,
      options: [
        for (final period in FinancePeriod.values)
          FilterOption(value: period, label: period.label(l10n)),
      ],
      onChanged: (period) {
        if (period != null || allTime) onChanged(period);
      },
    );
  }
}
