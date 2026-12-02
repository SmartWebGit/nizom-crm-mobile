import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/features/journal/domain/journal_month.dart';

/// Why a period cannot be exported, checked before asking the server (it refuses the same).
enum JournalExportPeriodError { fromAfterTo, tooLong }

/// The period «from — to» of a journal export (`POST /Export/journal`): both days included, at most
/// a year.
class JournalExportPeriod {
  const JournalExportPeriod({required this.from, required this.to});

  /// The month on screen, its 1st to its last day: what the web offers first too.
  factory JournalExportPeriod.ofMonth(JournalMonth month) =>
      JournalExportPeriod(
        from: DateTime(month.year, month.month),
        to: DateTime(month.year, month.month + 1, 0),
      );

  final DateTime from;
  final DateTime to;

  /// `null`: the server will take it.
  JournalExportPeriodError? get error {
    if (from.isAfter(to)) return JournalExportPeriodError.fromAfterTo;
    final yearLater = DateTime(from.year + 1, from.month, from.day);
    if (!to.isBefore(yearLater)) return JournalExportPeriodError.tooLong;
    return null;
  }

  /// `journal_2026-10-04_2026-10-10.xlsx`: the name of the shared file.
  String get fileName =>
      'journal_${formatApiDate(from)}_${formatApiDate(to)}.xlsx';

  JournalExportPeriod copyWith({DateTime? from, DateTime? to}) =>
      JournalExportPeriod(from: from ?? this.from, to: to ?? this.to);
}
