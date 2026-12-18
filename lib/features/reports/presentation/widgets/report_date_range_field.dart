import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_date_range_field.dart';

/// A filter of dates «from — to» (registration, birthday) in one calendar: `{ from, to }`, either
/// end may be empty.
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

  @override
  Widget build(BuildContext context) => AppDateRangeField(
    label: label,
    from: parseDate(value?['from']),
    to: parseDate(value?['to']),
    openEnd: true,
    onChanged: (from, to) => onChanged({
      ...?value,
      'from': formatApiDate(from),
      'to': to == null ? null : formatApiDate(to),
    }),
    onCleared: () => onChanged({...?value, 'from': null, 'to': null}),
  );
}
