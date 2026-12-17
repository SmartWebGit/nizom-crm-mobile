import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_date_picker_field.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_labeled_field.dart';

/// A filter of dates «from — to» (registration, birthday): `{ from, to }`, either end may be empty.
class ReportDateRangeField extends StatelessWidget {
  const ReportDateRangeField({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
  });

  final String label;

  /// `{ from, to }` as `YYYY-MM-DD`, or `null`.
  final Map<String, Object?>? value;
  final ValueChanged<Map<String, Object?>> onChanged;

  void _set(String end, DateTime? date) =>
      onChanged({...?value, end: date == null ? null : formatApiDate(date)});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AppLabeledField(
      label: label,
      child: Row(
        children: [
          Expanded(
            child: AppDatePickerField(
              label: l10n.reportsFrom,
              value: parseDate(value?['from']),
              onChanged: (date) => _set('from', date),
              onCleared: () => _set('from', null),
            ),
          ),
          const SizedBox(width: AppSpacing.s2),
          Expanded(
            child: AppDatePickerField(
              label: l10n.reportsTo,
              value: parseDate(value?['to']),
              onChanged: (date) => _set('to', date),
              onCleared: () => _set('to', null),
            ),
          ),
        ],
      ),
    );
  }
}
