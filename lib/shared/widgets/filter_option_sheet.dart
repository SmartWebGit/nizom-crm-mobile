import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_select.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_select_sheet.dart';
import 'package:nizom_crm_mobile/shared/widgets/filter_option_chip.dart';

/// The sheet of [FilterOptionChip]: the picker sheet of the app with "All" on top, which clears the
/// filter. Closes with a `SheetChoice`.
class FilterOptionSheet<T> extends StatelessWidget {
  const FilterOptionSheet({
    super.key,
    required this.title,
    required this.value,
    required this.options,
    this.clearable = true,
  });

  final String title;
  final T? value;
  final List<FilterOption<T>> options;
  final bool clearable;

  @override
  Widget build(BuildContext context) {
    return AppSelectSheet<T>(
      title: title,
      value: value,
      clearLabel: clearable ? context.l10n.filterAll : null,
      options: [
        for (final option in options)
          AppSelectOption<T>(
            value: option.value,
            label: option.label,
            caption: option.caption,
          ),
      ],
    );
  }
}
