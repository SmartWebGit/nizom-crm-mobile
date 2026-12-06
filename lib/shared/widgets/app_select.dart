import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_field_decoration.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_labeled_field.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_select_sheet.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_sheet.dart';
import 'package:nizom_crm_mobile/shared/widgets/sheet_choice.dart';

/// One choice of an [AppSelect].
class AppSelectOption<T> {
  const AppSelectOption({required this.value, required this.label});

  final T value;
  final String label;
}

/// Field that looks like [AppTextField] and picks one option from a bottom sheet (easier to hit
/// with a thumb than the small Material dropdown).
///
/// The widget holds no state: the caller keeps [value] and updates it in [onChanged].
/// Pass [clearLabel] to add a first row that resets the value to `null` (usually the "All" filter).
/// With [labelAbove] the label is printed above the field, like `AppTextField(labelAbove: true)`,
/// and [hint] is the placeholder inside: use it in forms where every field has its label above.
class AppSelect<T> extends StatelessWidget {
  const AppSelect({
    super.key,
    required this.label,
    required this.options,
    required this.value,
    required this.onChanged,
    this.hint,
    this.clearLabel,
    this.errorText,
    this.enabled = true,
    this.labelAbove = false,
  });

  final String label;
  final List<AppSelectOption<T>> options;

  /// The picked value, or `null` when nothing is picked.
  final T? value;
  final ValueChanged<T?> onChanged;
  final String? hint;
  final String? clearLabel;
  final String? errorText;
  final bool enabled;

  /// `true`: the label sits above the field and stays there; [hint] is the placeholder inside.
  /// `false`: the label is inside and floats onto the border when a value is picked.
  final bool labelAbove;

  String? get _selectedLabel {
    for (final option in options) {
      if (option.value == value) return option.label;
    }
    return null;
  }

  Future<void> _open(BuildContext context) async {
    final picked = await showAppSheet<SheetChoice<T>>(
      context,
      builder: (_) => AppSelectSheet<T>(
        title: label,
        options: options,
        value: value,
        clearLabel: clearLabel,
      ),
    );
    if (picked != null) onChanged(picked.value);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final selected = _selectedLabel;
    final textColor = enabled
        ? theme.colorScheme.onSurface
        : theme.colorScheme.onSurfaceVariant;

    final field = InkWell(
      borderRadius: AppRadius.mdBorder,
      onTap: enabled ? () => _open(context) : null,
      child: InputDecorator(
        isEmpty: selected == null,
        decoration: appFieldDecoration(
          context,
          label: labelAbove ? null : label,
          hint: hint,
          errorText: errorText,
          enabled: enabled,
          suffixIcon: const Icon(LucideIcons.chevronDown),
        ),
        child: Text(
          selected ?? '',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.bodyLarge?.copyWith(color: textColor),
        ),
      ),
    );

    if (!labelAbove) return field;
    return AppLabeledField(label: label, enabled: enabled, child: field);
  }
}
