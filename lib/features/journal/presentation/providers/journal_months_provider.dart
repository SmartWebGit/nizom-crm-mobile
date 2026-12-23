import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nizom_crm_mobile/features/journal/data/journal_repository.dart';
import 'package:nizom_crm_mobile/features/journal/domain/journal_month.dart';

/// Months the group has lessons in, oldest first. Argument: the group id.
final journalMonthsProvider = FutureProvider.autoDispose
    .family<List<JournalMonth>, int>(
      (ref, groupId) => ref.watch(journalRepositoryProvider).getMonths(groupId),
    );
