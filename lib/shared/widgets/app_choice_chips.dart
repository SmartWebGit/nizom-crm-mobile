import 'package:flutter/material.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/core/theme/app_motion.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';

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
            _ChoicePill(
              label: option.label,
              selected: option.value == value,
              onTap: enabled ? () => onChanged(option.value) : null,
            ),
        ],
      ),
    );
  }
}

class _ChoicePill extends StatelessWidget {
  const _ChoicePill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;

  /// `null` while the whole group is disabled.
  final VoidCallback? onTap;

  static const double _height = 40;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final colors = context.appColors;
    final foreground = selected ? colors.primaryText : scheme.onSurface;

    return Semantics(
      button: true,
      selected: selected,
      label: label,
      excludeSemantics: true,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          customBorder: const StadiumBorder(),
          child: AnimatedContainer(
            duration: AppMotion.resolve(context, AppMotion.fast),
            curve: AppMotion.curve,
            height: _height,
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s4),
            decoration: ShapeDecoration(
              color: selected ? colors.primarySoft : Colors.transparent,
              shape: StadiumBorder(
                side: BorderSide(
                  color: selected ? colors.primaryText : colors.inputBorder,
                ),
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (selected) ...[
                  Icon(Icons.check, size: 18, color: foreground),
                  const SizedBox(width: AppSpacing.s1),
                ],
                // A long label on a narrow screen is shortened, it never pushes out of the pill.
                Flexible(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: onTap == null
                          ? scheme.onSurfaceVariant
                          : foreground,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
