import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/features/journal/domain/journal_month.dart';
import 'package:nizom_crm_mobile/features/journal/domain/journal_month_grid.dart';
import 'package:nizom_crm_mobile/features/journal/domain/lesson_status.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/providers/journal_grid_provider.dart';

/// What a card of the mentor's group list says about the journal of the current month.
class GroupCardStats {
  const GroupCardStats({this.attendancePercent, this.journalMissing = false});

  factory GroupCardStats.of(JournalMonthGrid grid) {
    var sum = 0;
    var counted = 0;
    for (final student in grid.students) {
      final percent = student.attendancePercent;
      if (percent == null) continue;
      sum += percent;
      counted++;
    }
    return GroupCardStats(
      attendancePercent: counted == 0 ? null : (sum / counted).round(),
      journalMissing: grid.lessons.any(
        (lesson) =>
            lesson.status != LessonStatus.held &&
            isBeforeDushanbeToday(lesson.date),
      ),
    );
  }

  /// The average of the students' attendance this month; `null` while nothing is marked.
  final int? attendancePercent;

  /// A lesson of an earlier day of this month is still not held.
  final bool journalMissing;
}

/// Counted from the month table of the group's journal (the API has no such numbers on the group
/// itself). Asked only for the cards a mentor sees: one request per group.
final groupCardStatsProvider = FutureProvider.autoDispose
    .family<GroupCardStats, int>((ref, groupId) async {
      final grid = await ref.watch(
        journalGridProvider((
          groupId: groupId,
          month: JournalMonth.currentInDushanbe(),
        )).future,
      );
      return grid == null ? const GroupCardStats() : GroupCardStats.of(grid);
    });
