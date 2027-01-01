import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_sheet.dart';
import 'package:nizom_crm_mobile/shared/widgets/filter_chip_key.dart';
import 'package:nizom_crm_mobile/shared/widgets/filter_option_sheet.dart';
import 'package:nizom_crm_mobile/shared/widgets/sheet_choice.dart';

class FilterOption<T> {
  const FilterOption({required this.value, required this.label, this.caption});

  final T value;
  final String label;

  /// A second line in the sheet only, telling apart options that may bear the same name.
  final String? caption;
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
    this.clearable = true,
  });

  /// Name of the filter, shown when nothing is chosen and as the sheet title.
  final String title;
  final T? value;
  final List<FilterOption<T>> options;

  /// Called with `null` for "All" when [clearable] is true.
  final ValueChanged<T?> onChanged;

  /// When `false`, hides the "All" option and keeps the active pick when tapped again.
  final bool clearable;

  String? get _selectedLabel {
    for (final option in options) {
      if (option.value == value) return option.label;
    }
    return null;
  }

  Future<void> _open(BuildContext context) async {
    final result = await showAppSheet<SheetChoice<T>>(
      context,
      builder: (sheetContext) => FilterOptionSheet<T>(
        title: title,
        value: value,
        options: options,
        clearable: clearable,
      ),
    );
    if (result == null) return;
    final picked = result.value;
    if (!clearable && picked == null) return;
    onChanged(clearable && picked != null && picked == value ? null : picked);
  }

  @override
  Widget build(BuildContext context) {
    final selected = _selectedLabel;
    return FilterChipKey(
      label: selected ?? title,
      icon: LucideIcons.chevronDown,
      active: selected != null,
      semanticLabel: selected == null ? title : '$title: $selected',
      onTap: () => _open(context),
    );
  }
}
