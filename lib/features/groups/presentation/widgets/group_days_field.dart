import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/enums/weekday.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_sounds.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_choice_pill.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_labeled_field.dart';

/// The lesson days of the group form: seven pills Mon..Sun, any number of them picked. A tap
/// picks or drops a day. [errorText] goes under the pills.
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

  void _toggle(Weekday day) {
    AppSounds.select(); // design-ok: the same tick as AppChoiceChips, which picks only one
    onChanged(
      value.contains(day) ? ({...value}..remove(day)) : {...value, day},
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final error = errorText;
    return AppLabeledField(
      label: l10n.groupFormDays,
      enabled: enabled,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: AppSpacing.s2,
            runSpacing: AppSpacing.s2,
            children: [
              for (final day in Weekday.values)
                AppChoicePill(
                  label: day.shortLabel(l10n),
                  selected: value.contains(day),
                  onTap: enabled ? () => _toggle(day) : null,
                ),
            ],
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
