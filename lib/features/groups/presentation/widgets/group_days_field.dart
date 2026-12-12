import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/enums/weekday.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_labeled_field.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_select.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_toggle_keys.dart';

/// The lesson days of the group form: seven keys Mon..Sun in one row, any number of them on.
/// [errorText] goes under the keys.
class GroupDaysField extends StatelessWidget {
  const GroupDaysField({
    super.key,
    required this.value,
    required this.onChanged,
    this.errorText,
    this.enabled = true,
  });

  final Set<Weekday> value;
  final ValueChanged<Set<Weekday>> onChanged;
  final String? errorText;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final error = errorText;
    return AppLabeledField(
      label: l10n.groupFormDays,
      enabled: enabled,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppToggleKeys<Weekday>(
            options: [
              for (final day in Weekday.values)
                AppSelectOption(value: day, label: day.shortLabel(l10n)),
            ],
            value: value,
            enabled: enabled,
            onChanged: onChanged,
          ),
          if (error != null) ...[
            const SizedBox(height: AppSpacing.s1),
            Text(
              error,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.error,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
