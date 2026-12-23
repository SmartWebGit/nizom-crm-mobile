import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/features/journal/domain/journal_block.dart';
import 'package:nizom_crm_mobile/features/journal/domain/journal_view.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/providers/journal_navigation_provider.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/providers/journal_periods_provider.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/widgets/journal_discard_guard.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_segmented.dart';

/// "Day | Month": the two ways to look at the journal; "Day | Block" for a subgroup that studies
/// "by dates". Leaving the day with unsaved changes asks first, as every other way out of the
/// lesson does; the month table keeps nothing unsaved.
class JournalViewSwitch extends ConsumerWidget {
  const JournalViewSwitch({super.key, required this.groupId});

  final int groupId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final view = ref.watch(
      journalNavProvider(groupId).select((state) => state.view),
    );
    final byBlocks = ref.watch(
      journalActivePeriodProvider(groupId)
          .select((period) => period.value is JournalBlock),
    );

    Future<void> change(JournalView next) async {
      if (next == view) return;
      if (view == JournalView.day &&
          !await confirmDiscardJournalChanges(context, ref, groupId)) {
        return;
      }
      ref.read(journalNavProvider(groupId).notifier).selectView(next);
    }

    return AppSegmented<JournalView>(
      selected: view,
      onChanged: change,
      segments: [
        AppSegment(
          value: JournalView.day,
          label: l10n.journalViewDay,
          icon: LucideIcons.calendarDays,
        ),
        AppSegment(
          value: JournalView.month,
          label: byBlocks ? l10n.journalViewBlock : l10n.journalViewMonth,
          icon: LucideIcons.calendarDays,
        ),
      ],
    );
  }
}
