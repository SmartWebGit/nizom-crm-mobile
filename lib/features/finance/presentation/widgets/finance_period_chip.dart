import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/features/finance/domain/finance_period.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/finance_labels.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_date_range_sheet.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_sheet.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_toast.dart';
import 'package:nizom_crm_mobile/shared/widgets/filter_option_chip.dart';
import 'package:nizom_crm_mobile/shared/widgets/sheet_choice.dart';

/// The period of a money screen: today, yesterday, this or last month, or any days «from — to»
/// ("Custom period" opens one calendar for both ends, as the web's period filter). Without
/// [allTime] a period is always chosen (picking the chosen one again keeps it); with it,
/// unpicking means all time.
class FinancePeriodChip extends StatelessWidget {
  const FinancePeriodChip({
    super.key,
    required this.value,
    required this.onChanged,
    this.allTime = false,
    this.maxDays = defaultMaxDays,
  });

  final FinancePeriod? value;
  final ValueChanged<FinancePeriod?> onChanged;
  final bool allTime;

  /// The longest period «Custom period» may be, in days; the server refuses a longer one (a year
  /// for the money screens, 92 days for the reports' analytics).
  final int maxDays;

  /// The money screens' limit: a year (`nizom-docs/api/cash-control.md`).
  static const int defaultMaxDays = 365;

  /// How far back the calendar goes: the money history of a center is a few years.
  static const int _yearsBack = 10;

  /// The "Custom period" row of the sheet: it carries no days, it asks for them.
  static final FinancePeriod _ask = FinancePeriod.custom(
    from: DateTime(2000),
    to: DateTime(2000),
  );

  Future<void> _pickDays(BuildContext context) async {
    if (!context.mounted) return;
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final today = parseDate(dushanbeToday())!;
    final days = value?.isCustom == true ? value!.range() : null;
    final picked = await showAppSheet<SheetChoice<AppDateRange>>(
      context,
      builder: (_) => AppDateRangeSheet(
        title: l10n.periodCustom,
        first: DateTime(today.year - _yearsBack, today.month, today.day),
        last: today,
        from: days?.from,
        to: days?.to,
      ),
    );
    final range = picked?.value;
    if (range == null) return;
    final period = FinancePeriod.custom(
      from: range.from,
      to: range.to ?? range.from,
    );
    if (period.days() > maxDays) {
      messenger.showWarning(l10n.periodTooLong(maxDays));
      return;
    }
    onChanged(period);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final current = value;
    return FilterOptionChip<FinancePeriod>(
      title: allTime ? l10n.periodAllTime : l10n.periodTitle,
      value: current,
      clearable: allTime,
      options: [
        for (final period in FinancePeriod.values)
          FilterOption(value: period, label: period.label(l10n)),
        if (current != null && current.isCustom)
          FilterOption(value: current, label: current.label(l10n)),
        FilterOption(value: _ask, label: l10n.periodCustom),
      ],
      onChanged: (period) {
        if (period == _ask) {
          _pickDays(context);
        } else if (period != null || allTime) {
          onChanged(period);
        }
      },
    );
  }
}
