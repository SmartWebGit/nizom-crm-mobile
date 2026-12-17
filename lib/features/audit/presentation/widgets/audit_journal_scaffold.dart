import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/finance/domain/finance_period.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/widgets/finance_period_chip.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_filter_bar.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_list_screen.dart';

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
    return AppListScreen(
      title: title,
      // The hint can take two lines, so it stands above the chips, not under the title.
      filters: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.screenH,
              0,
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
          AppFilterBar(
            chips: [
              FinancePeriodChip(
                value: period,
                onChanged: (value) {
                  if (value != null) onPeriod(value);
                },
              ),
              ...filters,
            ],
          ),
        ],
      ),
      list: list,
    );
  }
}
