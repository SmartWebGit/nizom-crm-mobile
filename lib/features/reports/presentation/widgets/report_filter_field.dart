import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/utils/json_readers.dart';
import 'package:nizom_crm_mobile/features/reports/domain/report_catalog.dart';
import 'package:nizom_crm_mobile/features/reports/presentation/widgets/report_date_range_field.dart';
import 'package:nizom_crm_mobile/features/reports/presentation/widgets/report_multi_choice.dart';
import 'package:nizom_crm_mobile/features/reports/presentation/widgets/report_number_range_field.dart';
import 'package:nizom_crm_mobile/features/reports/presentation/widgets/report_options_loader.dart';
import 'package:nizom_crm_mobile/features/reports/presentation/widgets/report_text_filter_field.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_choice_chips.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_select.dart';

/// One filter of a report, drawn by its kind from the catalog: a list, several values, yes/no,
/// dates or numbers «from — to», or text. [draft] is every filter being edited, for the lists that
/// depend on another filter (the groups of a course).
class ReportFilterField extends StatelessWidget {
  const ReportFilterField({
    super.key,
    required this.filter,
    required this.draft,
    required this.onChanged,
  });

  final ReportFilterSpec filter;
  final Map<String, Object?> draft;
  final ValueChanged<Object?> onChanged;

  Object? get _value => draft[filter.key];

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final value = _value;

    return switch (filter.type) {
      ReportFilterType.select => ReportOptionsLoader(
        filter: filter,
        draft: draft,
        builder: (options, failed) => AppSelect<Object>(
          label: filter.title,
          options: [
            for (final option in options ?? const <ReportOption>[])
              AppSelectOption(value: option.value, label: option.title),
          ],
          value: value,
          hint: failed ? l10n.reportsOptionsFailed : l10n.reportsAny,
          clearLabel: l10n.reportsAny,
          enabled: options != null,
          onChanged: onChanged,
        ),
      ),
      ReportFilterType.multiselect => ReportOptionsLoader(
        filter: filter,
        draft: draft,
        builder: (options, failed) => ReportMultiChoice(
          label: failed ? l10n.reportsOptionsFailed : filter.title,
          options: options ?? const [],
          value: value is List ? value : const [],
          onChanged: onChanged,
        ),
      ),
      ReportFilterType.boolean => AppChoiceChips<bool?>(
        label: filter.title,
        options: [
          AppSelectOption(value: null, label: l10n.reportsAny),
          AppSelectOption(value: true, label: l10n.reportsYes),
          AppSelectOption(value: false, label: l10n.reportsNo),
        ],
        value: value is bool ? value : null,
        onChanged: onChanged,
      ),
      ReportFilterType.dateRange => ReportDateRangeField(
        label: filter.title,
        value: jsonObject(value),
        onChanged: onChanged,
      ),
      ReportFilterType.numberRange => ReportNumberRangeField(
        label: filter.title,
        value: jsonObject(value),
        onChanged: onChanged,
      ),
      ReportFilterType.text => ReportTextFilterField(
        label: filter.title,
        value: value is String ? value : null,
        onChanged: onChanged,
      ),
      ReportFilterType.unknown => const SizedBox.shrink(),
    };
  }
}
