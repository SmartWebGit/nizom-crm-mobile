import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/theme/app_sounds.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_select.dart';
import 'package:nizom_crm_mobile/shared/widgets/sheet_choice.dart';

/// The sheet of [AppSelect]: a title, the options with the current one checked, and the "clear"
/// row when [clearLabel] is set. Closes with a [SheetChoice].
class AppSelectSheet<T> extends StatelessWidget {
  const AppSelectSheet({
    super.key,
    required this.title,
    required this.options,
    required this.value,
    required this.clearLabel,
  });

  final String title;
  final List<AppSelectOption<T>> options;
  final T? value;
  final String? clearLabel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final hasClear = clearLabel != null;
    final itemCount = options.length + (hasClear ? 1 : 0);

    return SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.screenH,
              0,
              AppSpacing.screenH,
              AppSpacing.s2,
            ),
            child: Text(title, style: theme.textTheme.titleMedium),
          ),
          Flexible(
            child: ListView.builder(
              shrinkWrap: true,
              itemCount: itemCount,
              itemBuilder: (context, index) {
                if (hasClear && index == 0) {
                  return ListTile(
                    title: Text(clearLabel!),
                    selected: value == null,
                    trailing: value == null
                        ? const Icon(LucideIcons.check)
                        : null,
                    onTap: () {
                      AppSounds.select();
                      Navigator.of(context).pop(SheetChoice<T>(null));
                    },
                  );
                }
                final option = options[hasClear ? index - 1 : index];
                final isSelected = option.value == value;
                return ListTile(
                  title: Text(option.label),
                  selected: isSelected,
                  trailing: isSelected ? const Icon(LucideIcons.check) : null,
                  onTap: () {
                    AppSounds.select();
                    Navigator.of(context).pop(SheetChoice<T>(option.value));
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
