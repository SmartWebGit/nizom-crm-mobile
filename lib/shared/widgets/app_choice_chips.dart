import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/sound/app_sound.dart';
import 'package:nizom_crm_mobile/core/sound/app_sounds.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_choice_pill.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_labeled_field.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_select.dart';

/// Picks one of a few options (up to about eight short ones) right in the form: every option is a
/// pill, the picked one is highlighted with a check. One tap, nothing opens on top. For a long or
/// changing list (mentors, groups) use [AppSelect], which opens a list in a bottom sheet.
///
/// The widget holds no state: the caller keeps [value] and updates it in [onChanged].
class AppChoiceChips<T> extends StatelessWidget {
  const AppChoiceChips({
    super.key,
    required this.label,
    required this.options,
    required this.value,
    required this.onChanged,
    this.enabled = true,
  });

  final String label;
  final List<AppSelectOption<T>> options;

  /// The picked value, or `null` when nothing is picked yet.
  final T? value;
  final ValueChanged<T> onChanged;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    return AppLabeledField(
      label: label,
      enabled: enabled,
      child: Wrap(
        spacing: AppSpacing.s2,
        runSpacing: AppSpacing.s2,
        children: [
          for (final option in options)
            AppChoicePill(
              label: option.label,
              selected: option.value == value,
              onTap: enabled
                  ? () {
                      onChanged(option.value);
                      AppSounds.play(AppSound.tap);
                    }
                  : null,
            ),
        ],
      ),
    );
  }
}
