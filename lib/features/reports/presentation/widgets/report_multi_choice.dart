import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/reports/domain/report_catalog.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_choice_pill.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_labeled_field.dart';

/// A filter of several values at once (states, payment methods): pills, any number of them on.
/// None on is "any".
class ReportMultiChoice extends StatelessWidget {
  const ReportMultiChoice({
    super.key,
    required this.label,
    required this.options,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final List<ReportOption> options;
  final List<Object?> value;
  final ValueChanged<List<Object?>> onChanged;

  void _toggle(Object option) => onChanged(
    value.contains(option)
        ? [
            for (final v in value)
              if (v != option) v,
          ]
        : [...value, option],
  );

  @override
  Widget build(BuildContext context) {
    return AppLabeledField(
      label: label,
      child: Wrap(
        spacing: AppSpacing.s2,
        runSpacing: AppSpacing.s2,
        children: [
          for (final option in options)
            AppChoicePill(
              label: option.title,
              selected: value.contains(option.value),
              onTap: () => _toggle(option.value),
            ),
        ],
      ),
    );
  }
}
