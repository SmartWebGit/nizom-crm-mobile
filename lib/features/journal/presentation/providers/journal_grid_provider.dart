import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nizom_crm_mobile/features/journal/data/journal_repository.dart';
import 'package:nizom_crm_mobile/features/journal/domain/journal_month_grid.dart';

import 'package:nizom_crm_mobile/features/journal/presentation/providers/journal_lessons_provider.dart';

/// The month as a table (`GET /api/Journal/{groupId}/month`). `null` data: a month without
/// lessons, which is not an error.
final journalGridProvider = FutureProvider.autoDispose
    .family<JournalMonthGrid?, JournalMonthKey>(
      (ref, key) => ref
          .watch(journalRepositoryProvider)
          .getMonthGrid(
            key.groupId,
            year: key.month.year,
            month: key.month.month,
          ),
    );
