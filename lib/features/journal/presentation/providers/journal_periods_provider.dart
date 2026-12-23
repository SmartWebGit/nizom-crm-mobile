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

/// The month or the lesson block on screen: the user's pick, else the default one. `null` data: no
/// lessons at all.
final journalActivePeriodProvider = Provider.autoDispose
    .family<AsyncValue<JournalPeriod?>, int>((ref, groupId) {
      final periods = ref.watch(journalPeriodsProvider(groupId));
      final picked = ref.watch(journalNavProvider(groupId)).period;
      return periods.whenData(
        (list) => activePeriod(
          list,
          picked: picked,
          current: JournalMonth.currentInDushanbe(),
        ),
      );
    });
