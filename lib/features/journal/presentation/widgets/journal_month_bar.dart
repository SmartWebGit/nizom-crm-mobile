import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/features/journal/domain/journal_block.dart';
import 'package:nizom_crm_mobile/features/journal/domain/journal_month.dart';
import 'package:nizom_crm_mobile/features/journal/domain/journal_period.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/providers/journal_navigation_provider.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/providers/journal_periods_provider.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/widgets/journal_block_bar.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/widgets/journal_discard_guard.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_period_stepper.dart';

/// `‹ November 2026 ▾ ›`: moves between the months the group has lessons in; a tap on the month
/// opens them all. A subgroup that studies "by dates" gets its lesson blocks instead
/// ([JournalBlockBar]). Draws nothing until they are known and when there is nothing to choose
/// from; a failed load is shown by the day below, once.
class JournalMonthBar extends ConsumerWidget {
  const JournalMonthBar({super.key, required this.groupId});

  final int groupId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final periods =
        ref.watch(journalPeriodsProvider(groupId)).value ??
        const <JournalPeriod>[];
    final active = ref.watch(journalActivePeriodProvider(groupId)).value;

    Future<void> select(JournalPeriod period) async {
      if (!await confirmDiscardJournalChanges(context, ref, groupId)) return;
      ref.read(journalNavProvider(groupId).notifier).selectPeriod(period);
    }

    if (active is JournalBlock) {
      return JournalBlockBar(
        blocks: periods.whereType<JournalBlock>().toList(),
        active: active,
        onChanged: select,
      );
    }
    final months = periods.whereType<JournalMonth>().toList();
    if (active is! JournalMonth || months.isEmpty) {
      return const SizedBox.shrink();
    }
    return AppPeriodStepper.month(
      value: active.from,
      first: months.first.from,
      last: months.last.from,
      isAllowed: (month) => months.contains(JournalMonth.of(month)),
      onChanged: (month) => select(JournalMonth.of(month)),
    );
  }
}
