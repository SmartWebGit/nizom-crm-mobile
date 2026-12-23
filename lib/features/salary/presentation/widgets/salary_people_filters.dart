import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/features/salary/domain/payroll_close.dart';
import 'package:nizom_crm_mobile/features/salary/domain/salary_row_filter.dart';
import 'package:nizom_crm_mobile/features/salary/presentation/providers/salary_providers.dart';
import 'package:nizom_crm_mobile/features/salary/presentation/salary_labels.dart';
import 'package:nizom_crm_mobile/l10n/app_localizations.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_filter_bar.dart';
import 'package:nizom_crm_mobile/shared/widgets/filter_option_chip.dart';

/// The search by name and the chips above the month's people, as the web's month closing:
/// level ("Needs fixing" first), status and who, teachers or employees.
class SalaryPeopleFilters extends ConsumerWidget {
  const SalaryPeopleFilters({super.key, required this.rows});

  /// Everybody of the month: the levels say how many people are in each.
  final List<PayrollCloseRow> rows;

  String _levelLabel(AppLocalizations l10n, PayrollCloseLevel level) =>
      '${level.label(l10n)} · ${rows.where((row) => row.level == level).length}';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final level = ref.watch(salaryLevelFilterProvider);
    final status = ref.watch(salaryStatusFilterProvider);
    final person = ref.watch(salaryPersonFilterProvider);

    return AppFilterBar(
      inset: false,
      searchHint: l10n.salarySearchHint,
      // The block is rebuilt after a reload: the field comes back with what was typed.
      searchInitial: ref.read(salarySearchProvider) ?? '',
      onSearch: ref.read(salarySearchProvider.notifier).set,
      onReset: level != null || status != null || person != null
          ? () {
              ref.read(salaryLevelFilterProvider.notifier).set(null);
              ref.read(salaryStatusFilterProvider.notifier).set(null);
              ref.read(salaryPersonFilterProvider.notifier).set(null);
            }
          : null,
      chips: [
        FilterOptionChip<PayrollCloseLevel>(
          title: l10n.salaryLevelFilter,
          value: level,
          options: [
            for (final value in PayrollCloseLevel.values.reversed)
              FilterOption(value: value, label: _levelLabel(l10n, value)),
          ],
          onChanged: ref.read(salaryLevelFilterProvider.notifier).set,
        ),
        FilterOptionChip<SalaryRowStatus>(
          title: l10n.filterStatus,
          value: status,
          options: [
            for (final value in SalaryRowStatus.values)
              FilterOption(value: value, label: value.label(l10n)),
          ],
          onChanged: ref.read(salaryStatusFilterProvider.notifier).set,
        ),
        FilterOptionChip<SalaryPersonKind>(
          title: l10n.salaryPersonFilter,
          value: person,
          options: [
            for (final value in SalaryPersonKind.values)
              FilterOption(value: value, label: value.label(l10n)),
          ],
          onChanged: ref.read(salaryPersonFilterProvider.notifier).set,
        ),
      ],
    );
  }
}
