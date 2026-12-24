import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/shared/widgets/filter_option_chip.dart';

/// The filter by length above the courses and the clusters: a whole number of months, which the
/// server matches exactly. `null` is "All".
class CourseMonthsChip extends StatelessWidget {
  const CourseMonthsChip({
    super.key,
    required this.value,
    required this.onChanged,
  });

  final int? value;
  final ValueChanged<int?> onChanged;

  /// The usual lengths; the form allows up to 60 (`CourseFormRules`).
  static const options = [1, 2, 3, 4, 5, 6, 8, 9, 10, 12, 18, 24];

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return FilterOptionChip<int>(
      title: l10n.coursesFilterDuration,
      value: value,
      options: [
        for (final months in options)
          FilterOption(value: months, label: l10n.coursesMonths(months)),
      ],
      onChanged: onChanged,
    );
  }
}
