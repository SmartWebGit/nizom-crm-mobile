import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/providers/journal_months_provider.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/providers/journal_navigation_provider.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/widgets/journal_discard_guard.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_icon_button.dart';

/// `‹ November 2026 ›`: moves between the months the group has lessons in. Draws nothing until
/// the months are known and when there is nothing to choose from; a failed load is shown by the
/// day below, once.
class JournalMonthBar extends ConsumerWidget {
  const JournalMonthBar({super.key, required this.groupId});

  final int groupId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final months = ref.watch(journalMonthsProvider(groupId)).valueOrNull;
    final active = ref.watch(journalActiveMonthProvider(groupId)).valueOrNull;
    if (months == null || months.isEmpty || active == null) {
      return const SizedBox.shrink();
    }

    final l10n = context.l10n;
    final sorted = [...months]..sort();
    final index = sorted.indexOf(active);

    Future<void> go(int target) async {
      if (!await confirmDiscardJournalChanges(context, ref, groupId)) return;
      ref
          .read(journalNavProvider(groupId).notifier)
          .selectMonth(sorted[target]);
    }

    return Row(
      children: [
        AppIconButton(
          icon: LucideIcons.chevronLeft,
          tooltip: l10n.journalPreviousMonth,
          onPressed: index > 0 ? () => go(index - 1) : null,
        ),
        Expanded(
          child: Text(
            formatMonthYear(l10n, active.month, active.year),
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleSmall,
          ),
        ),
        AppIconButton(
          icon: LucideIcons.chevronRight,
          tooltip: l10n.journalNextMonth,
          onPressed: index >= 0 && index < sorted.length - 1
              ? () => go(index + 1)
              : null,
        ),
      ],
    );
  }
}
