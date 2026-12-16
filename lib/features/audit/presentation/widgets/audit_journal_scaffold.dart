import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/finance/domain/finance_period.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/widgets/finance_period_chip.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_back_button.dart';

/// The frame of a read-only journal: the title, a hint, the period with the [filters] in one row
/// that scrolls sideways, and the [list] below.
class AuditJournalScaffold extends StatelessWidget {
  const AuditJournalScaffold({
    super.key,
    required this.title,
    required this.hint,
    required this.period,
    required this.onPeriod,
    required this.filters,
    required this.list,
  });

  final String title;
  final String hint;
  final FinancePeriod period;
  final ValueChanged<FinancePeriod> onPeriod;
  final List<Widget> filters;
  final Widget list;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        leading: const AppBackButton(),
        leadingWidth: AppBackButton.width,
        title: Text(title),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.screenH,
              AppSpacing.s2,
              AppSpacing.screenH,
              AppSpacing.s2,
            ),
            child: Text(
              hint,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.screenH),
            child: Row(
              spacing: AppSpacing.s2,
              children: [
                FinancePeriodChip(
                  value: period,
                  onChanged: (value) {
                    if (value != null) onPeriod(value);
                  },
                ),
                ...filters,
              ],
            ),
          ),
          Expanded(child: list),
        ],
      ),
    );
  }
}
