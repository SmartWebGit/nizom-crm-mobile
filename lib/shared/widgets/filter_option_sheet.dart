import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_sounds.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/shared/widgets/filter_option_chip.dart';
import 'package:nizom_crm_mobile/shared/widgets/sheet_choice.dart';

/// The sheet of [FilterOptionChip]: a title and the options with the current one checked. Closes
/// with a [SheetChoice].
class FilterOptionSheet<T> extends StatelessWidget {
  const FilterOptionSheet({
    super.key,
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
        trailing: selected
            ? Icon(LucideIcons.check, color: scheme.primary)
            : null,
        onTap: () {
          AppSounds.select();
          Navigator.of(context).pop(SheetChoice<T>(optionValue));
        },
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
