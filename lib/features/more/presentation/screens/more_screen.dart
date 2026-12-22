import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/auth/auth_controller.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/navigation/app_modules.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/theme/screen_insets.dart';
import 'package:nizom_crm_mobile/features/more/presentation/more_entries.dart';
import 'package:nizom_crm_mobile/features/more/presentation/widgets/more_entry_tile.dart';
import 'package:nizom_crm_mobile/features/unmarked/presentation/providers/unmarked_providers.dart';
import 'package:nizom_crm_mobile/shared/widgets/section_divider.dart';

/// "More", the staff's fifth tab: every screen of the branch that has no tab of its own, grouped
/// as on the web's side menu (money, people, study, reports, settings). Only what the role may open
/// is listed, so an empty group is not shown.
class MoreScreen extends ConsumerWidget {
  const MoreScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final role = ref.watch(currentRoleProvider);
    final sections = role == null
        ? const <Never, Never>{}
        : visibleMoreEntries(role);
    final unmarked = ref.watch(unmarkedCountProvider).value ?? 0;

    return ListView(
      padding: context.screenPadding,
      children: [
        Text(l10n.navMore, style: Theme.of(context).textTheme.titleLarge),
        for (final MapEntry(key: section, value: entries)
            in sections.entries) ...[
          const SizedBox(height: AppSpacing.s4),
          SectionDivider(label: section.label(l10n)),
          const SizedBox(height: AppSpacing.s2),
          for (final entry in entries)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.s2),
              child: MoreEntryTile(
                entry: entry,
                count: entry.path == AppRoutes.unmarkedLessons ? unmarked : 0,
              ),
            ),
        ],
      ],
    );
  }
}
