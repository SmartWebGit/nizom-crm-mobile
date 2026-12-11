import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_sheet.dart';
import 'package:nizom_crm_mobile/shared/widgets/edge_pressable.dart';
import 'package:nizom_crm_mobile/shared/widgets/filter_option_sheet.dart';
import 'package:nizom_crm_mobile/shared/widgets/sheet_choice.dart';

class FilterOption<T> {
  const FilterOption({required this.value, required this.label});

  final T value;
  final String label;
}

/// A filter shown as a key with an edge ("Course ▾"), like a row of the app. Tapping opens a sheet
/// with the options and an "All" row that clears the filter; picking the chosen option again
/// clears it too. While a value is chosen the key is highlighted and shows that value's name.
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
    if (result == null) return;
    final picked = result.value;
    onChanged(picked != null && picked == value ? null : picked);
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final colors = context.appColors;
    final selected = _selectedLabel;
    final active = selected != null;
    final tile = colors.tile(active ? TileState.selected : TileState.normal);
    final foreground = active ? colors.primaryText : scheme.onSurfaceVariant;
    return EdgePressable(
      onTap: () => _open(context),
      face: tile.fill,
      edge: tile.edge,
      border: tile.border,
      selected: active,
      semanticLabel: selected == null ? title : '$title: $selected',
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: AppSizes.statusKey),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s3),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Flexible(
                child: Text(
                  selected ?? title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.labelLarge
                      ?.copyWith(color: foreground),
                ),
              ),
              const SizedBox(width: AppSpacing.s1),
              Icon(LucideIcons.chevronDown, size: 18, color: foreground),
            ],
          ),
        ),
      ),
    );
  }
}
