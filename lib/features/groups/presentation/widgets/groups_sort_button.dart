import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/features/groups/presentation/providers/groups_sort_provider.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_menu.dart';

/// "Next ▾": the three orders of the list in a menu hung from the button.
class GroupsSortButton extends ConsumerWidget {
  const GroupsSortButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final sort = ref.watch(groupsSortProvider);

    String label(GroupsSort value) => switch (value) {
      GroupsSort.nextLesson => l10n.groupsSortNext,
      GroupsSort.name => l10n.groupsSortName,
      GroupsSort.lowAttendance => l10n.groupsSortAttendance,
    };

    return Semantics(
      label: l10n.groupsSortTitle,
      child: Builder(
        // The menu hangs from the button itself, so it needs the button's own context.
        builder: (anchor) => AppButton(
          label: switch (sort) {
            GroupsSort.nextLesson => l10n.groupsSortNextShort,
            GroupsSort.name => l10n.groupsSortNameShort,
            GroupsSort.lowAttendance => l10n.groupsSortAttendanceShort,
          },
          icon: LucideIcons.arrowUpDown,
          variant: AppButtonVariant.outline,
          size: AppButtonSize.small,
          expanded: false,
          onPressed: () async {
            final picked = await showAppMenu<GroupsSort>(
              anchor,
              items: [
                for (final value in GroupsSort.values)
                  AppMenuItem(
                    value: value,
                    label: label(value),
                    icon: value == sort ? LucideIcons.check : null,
                  ),
              ],
            );
            if (picked != null) {
              ref.read(groupsSortProvider.notifier).state = picked;
            }
          },
        ),
      ),
    );
  }
}
