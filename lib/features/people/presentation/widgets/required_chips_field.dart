import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_choice_chips.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_select.dart';

/// A row of choice chips that must be answered: when [missing] is set, a line under the chips
/// says so (the form raises it after the first press of the button).
class RequiredChipsField<T> extends StatelessWidget {
  const RequiredChipsField({
    super.key,
    required this.label,
    required this.options,
    required this.value,
    required this.onChanged,
    required this.missing,
    required this.missingText,
    this.enabled = true,
  });

  final String label;
  final List<AppSelectOption<T>> options;
  final T? value;
  final ValueChanged<T> onChanged;
  final bool enabled;

  /// Whether to show [missingText] under the chips.
  final bool missing;
  final String missingText;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppChoiceChips<T>(
          label: label,
          options: options,
          value: value,
          enabled: enabled,
          onChanged: onChanged,
        ),
        if (missing) ...[
          const SizedBox(height: AppSpacing.s1),
          Text(
            missingText,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.error,
            ),
          ),
        ],
      ],
    );
  }
}
