import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nizom_crm_mobile/features/journal/data/journal_repository.dart';
import 'package:nizom_crm_mobile/features/journal/domain/journal_month.dart';
import 'package:nizom_crm_mobile/features/journal/domain/journal_navigation.dart';

import 'package:nizom_crm_mobile/features/journal/presentation/providers/journal_navigation_provider.dart';

/// Months the group has lessons in, oldest first. Argument: the group id.
final journalMonthsProvider = FutureProvider.autoDispose
    .family<List<JournalMonth>, int>(
      (ref, groupId) => ref.watch(journalRepositoryProvider).getMonths(groupId),
    );

/// The month on screen: the user's pick, else the default one. `null` data: no lessons at all.
final journalActiveMonthProvider = Provider.autoDispose
    .family<AsyncValue<JournalMonth?>, int>((ref, groupId) {
      final months = ref.watch(journalMonthsProvider(groupId));
      final picked = ref.watch(journalNavProvider(groupId)).month;
      return months.whenData(
        (list) =>
            picked ?? pickDefaultMonth(list, JournalMonth.currentInDushanbe()),
      );
    });
