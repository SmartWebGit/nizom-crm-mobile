import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nizom_crm_mobile/features/groups/domain/group_card_stats.dart';
import 'package:nizom_crm_mobile/features/journal/domain/journal_month.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/providers/journal_grid_provider.dart';

/// Counted from the month table of the group's journal (the API has no such numbers on the group
/// itself). Asked only for the cards a mentor sees: one request per group.
final groupCardStatsProvider = FutureProvider.autoDispose
    .family<GroupCardStats, int>((ref, groupId) async {
      final grid = await ref.watch(
        journalGridProvider((
          groupId: groupId,
          period: JournalMonth.currentInDushanbe(),
        )).future,
      );
      return grid == null ? const GroupCardStats() : GroupCardStats.of(grid);
    });
