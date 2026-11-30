import 'package:flutter/material.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';

import 'package:nizom_crm_mobile/shared/widgets/app_sheet.dart';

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
    final result = await showAppSheet<_Choice<T>>(
      context,
      builder: (sheetContext) =>
          _OptionSheet<T>(title: title, value: value, options: options),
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
                    Icons.keyboard_arrow_down,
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

/// Wrapper so "All" (null) can be told apart from "sheet dismissed" (also null).
class _Choice<T> {
  const _Choice(this.value);
  final T? value;
}

class _OptionSheet<T> extends StatelessWidget {
  const _OptionSheet({
    required this.title,
    required this.value,
    required this.options,
  });

  final String title;
  final T? value;
  final List<FilterOption<T>> options;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    Widget row(String label, T? optionValue) {
      final selected = optionValue == value;
      return ListTile(
        title: Text(label),
        trailing: selected ? Icon(Icons.check, color: scheme.primary) : null,
        onTap: () => Navigator.of(context).pop(_Choice<T>(optionValue)),
      );
    }

    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.7,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.s4,
                0,
                AppSpacing.s4,
                AppSpacing.s2,
              ),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  title,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
            ),
            Flexible(
              child: ListView(
                shrinkWrap: true,
                children: [
                  row(context.l10n.filterAll, null),
                  for (final option in options) row(option.label, option.value),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
