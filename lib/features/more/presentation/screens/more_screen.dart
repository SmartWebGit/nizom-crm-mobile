import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/auth/auth_controller.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/theme/screen_insets.dart';
import 'package:nizom_crm_mobile/features/candidates/presentation/providers/candidates_providers.dart';
import 'package:nizom_crm_mobile/features/desk/presentation/providers/desk_providers.dart';
import 'package:nizom_crm_mobile/features/more/presentation/more_lines.dart';
import 'package:nizom_crm_mobile/features/more/presentation/providers/more_pins_provider.dart';
import 'package:nizom_crm_mobile/features/more/presentation/widgets/more_section_block.dart';
import 'package:nizom_crm_mobile/features/reports/presentation/providers/reports_providers.dart';
import 'package:nizom_crm_mobile/features/search/presentation/widgets/search_button.dart';
import 'package:nizom_crm_mobile/features/unmarked/presentation/providers/unmarked_providers.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_form_hint.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_refresh.dart';

/// "More", the staff's fifth tab: every screen of the branch that has no tab of its own, grouped
/// as on the web's side menu (money, people, study, reports, settings). Only what the role may open
/// is listed, so an empty group is not shown. The lines the person pinned stand on top instead of
/// in their groups; the magnifier finds any screen, person or group.
class MoreScreen extends ConsumerWidget {
  const MoreScreen({super.key});

  Future<void> _refresh(WidgetRef ref) async {
    ref.invalidate(unmarkedCountProvider);
    if (ref.read(deskCashAlertsProvider.exists)) {
      ref.invalidate(deskCashAlertsProvider);
    }
    if (ref.read(deskDebtsProvider.exists)) ref.invalidate(deskDebtsProvider);
    if (ref.read(deskNewCandidatesProvider.exists)) {
      ref.invalidate(deskNewCandidatesProvider);
    }
    if (ref.read(attentionProvider.exists)) ref.invalidate(attentionProvider);
    await ref.read(unmarkedCountProvider.future);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final role = ref.watch(currentRoleProvider);
    final lines = role == null
        ? null
        : moreLines(role, pins: ref.watch(morePinsProvider));

    return AppRefresh(
      onRefresh: () => _refresh(ref),
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: context.screenPadding,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n.navMore,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ),
              const SearchButton(),
            ],
          ),
          if (lines != null) ...[
            if (lines.pinned.isEmpty) ...[
              const SizedBox(height: AppSpacing.s2),
              AppFormHint(l10n.morePinHint),
            ] else
              MoreSectionBlock(
                label: l10n.morePinned,
                entries: lines.pinned,
                pinned: true,
              ),
            for (final MapEntry(key: section, value: entries)
                in lines.sections.entries)
              MoreSectionBlock(
                key: ValueKey(section),
                label: section.label(l10n),
                entries: entries,
              ),
          ],
        ],
      ),
    );
  }
}
