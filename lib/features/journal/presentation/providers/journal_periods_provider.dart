import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nizom_crm_mobile/features/journal/data/journal_repository.dart';
import 'package:nizom_crm_mobile/features/journal/domain/journal_block.dart';
import 'package:nizom_crm_mobile/features/journal/domain/journal_month.dart';
import 'package:nizom_crm_mobile/features/journal/domain/journal_navigation.dart';
import 'package:nizom_crm_mobile/features/journal/domain/journal_period.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/providers/journal_months_provider.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/providers/journal_navigation_provider.dart';

/// Lesson blocks of a cluster subgroup that studies "by dates", oldest first; empty for every other
/// group. Argument: the group id.
final journalBlocksProvider = FutureProvider.autoDispose
    .family<List<JournalBlock>, int>(
      (ref, groupId) => ref.watch(journalRepositoryProvider).getBlocks(groupId),
    );

/// What the journal is split into, oldest first: the lesson blocks when the group has them, else
/// the months with lessons. Both are asked for at once, so an ordinary group waits no longer.
final journalPeriodsProvider = Provider.autoDispose
    .family<AsyncValue<List<JournalPeriod>>, int>((ref, groupId) {
      final blocks = ref.watch(journalBlocksProvider(groupId));
      final months = ref.watch(journalMonthsProvider(groupId));
      if (blocks.value?.isEmpty ?? false) {
        return months.whenData((list) => [...list]..sort());
      }
      return blocks.whenData((list) => list);
    });

/// The month or the lesson block on screen: the user's pick, else the one shown so far, else the
/// default one. `null` data: no lessons at all.
final journalActivePeriodProvider = NotifierProvider.autoDispose
    .family<JournalActivePeriod, AsyncValue<JournalPeriod?>, int>(
      JournalActivePeriod.new,
    );

class JournalActivePeriod extends Notifier<AsyncValue<JournalPeriod?>> {
  JournalActivePeriod(this.groupId);

  final int groupId;

  /// Outlives a reload of the list, so the screen stays where it was.
  JournalPeriod? _shown;

  @override
  AsyncValue<JournalPeriod?> build() {
    final periods = ref.watch(journalPeriodsProvider(groupId));
    final nav = ref.watch(journalNavProvider(groupId));
    return periods.whenData((list) {
      final targetDate = nav.targetDate;
      final picked =
          nav.period ??
          (targetDate == null
              ? null
              : periodOfDate(
                  list.whereType<JournalBlock>().toList(),
                  targetDate,
                ));
      return _shown = activePeriod(
        list,
        picked: picked,
        shown: _shown,
        current: JournalMonth.currentInDushanbe(),
      );
    });
  }

  /// A block equals itself after a change (its id is the same), but its new name must be shown.
  @override
  bool updateShouldNotify(
    AsyncValue<JournalPeriod?> previous,
    AsyncValue<JournalPeriod?> next,
  ) => previous != next || !identical(previous.value, next.value);
}
