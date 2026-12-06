import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_sheet.dart';
import 'package:nizom_crm_mobile/shared/widgets/filter_option_sheet.dart';
import 'package:nizom_crm_mobile/shared/widgets/sheet_choice.dart';

class FilterOption<T> {
  const FilterOption({required this.value, required this.label});

  final T value;
  final String label;
}

/// A filter shown as a pill ("Status ▾"). Tapping opens a bottom sheet with the options and an
/// "All" row that clears the filter. Highlighted while a value is chosen.
class FilterOptionChip<T> extends StatelessWidget {
  const FilterOptionChip({
    super.key,
    required this.title,
    required this.value,
    required this.options,
    required this.onChanged,
  });

  /// Name of the filter, shown when nothing is chosen and as the sheet title.
  final String title;
  final T? value;
  final List<FilterOption<T>> options;

  /// Called with `null` for "All".
  final ValueChanged<T?> onChanged;

  String? get _selectedLabel {
    for (final option in options) {
      if (option.value == value) return option.label;
    }
    return null;
  }

  Future<void> _open(BuildContext context) async {
    final result = await showAppSheet<SheetChoice<T>>(
      context,
      builder: (sheetContext) =>
          FilterOptionSheet<T>(title: title, value: value, options: options),
    );
    if (result != null) onChanged(result.value);
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final colors = context.appColors;
    final selected = _selectedLabel;
    final active = selected != null;
    return Semantics(
      button: true,
      selected: active,
      label: title,
      child: Material(
        // White on the grey screen (like a field), so the pill does not melt into it.
        color: active ? colors.primarySoft : colors.card,
        shape: StadiumBorder(
          side: BorderSide(
            color: active
                ? scheme.primary.withValues(alpha: 0.4)
                : colors.inputBorder,
            width: AppSizes.border,
          ),
        ),
        child: InkWell(
          customBorder: const StadiumBorder(),
          onTap: () => _open(context),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 36),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s3),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Flexible(
                    child: Text(
                      selected ?? title,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.labelLarge?.copyWith(
                        color: active
                            ? colors.primaryText
                            : scheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.s1),
                  Icon(
                    LucideIcons.chevronDown,
                    size: 18,
                    color: active
                        ? colors.primaryText
                        : scheme.onSurfaceVariant,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
