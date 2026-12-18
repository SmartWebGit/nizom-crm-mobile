import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/features/journal/domain/journal_month.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/providers/journal_months_provider.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/providers/journal_navigation_provider.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/widgets/journal_discard_guard.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_period_stepper.dart';

/// `‹ November 2026 ▾ ›`: moves between the months the group has lessons in; a tap on the month
/// opens them all. Draws nothing until the months are known and when there is nothing to choose
/// from; a failed load is shown by the day below, once.
class JournalMonthBar extends ConsumerWidget {
  const JournalMonthBar({super.key, required this.groupId});

  final int groupId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final months = ref.watch(journalMonthsProvider(groupId)).value;
    final active = ref.watch(journalActiveMonthProvider(groupId)).value;
    if (months == null || months.isEmpty || active == null) {
      return const SizedBox.shrink();
    }

    final sorted = [...months]..sort();
    DateTime asDate(JournalMonth month) => DateTime(month.year, month.month);

    return AppPeriodStepper.month(
      value: asDate(active),
      first: asDate(sorted.first),
      last: asDate(sorted.last),
      isAllowed: (month) => months.contains(JournalMonth.of(month)),
      onChanged: (month) async {
        if (!await confirmDiscardJournalChanges(context, ref, groupId)) return;
        ref
            .read(journalNavProvider(groupId).notifier)
            .selectMonth(JournalMonth.of(month));
      },
    );
  }
}
