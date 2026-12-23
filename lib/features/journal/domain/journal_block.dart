import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/core/utils/json_readers.dart';
import 'package:nizom_crm_mobile/features/journal/domain/journal_period.dart';
import 'package:nizom_crm_mobile/l10n/app_localizations.dart';

/// A lesson block of a cluster subgroup that studies "by dates": 1, 3 and 5 December, then 15, 19
/// and 20 (`GET /api/Journal/{groupId}/periods`, `nizom-docs/api/journal.md` §4.1). It takes the
/// place of the month in the journal, and may run over the end of a month or a year.
class JournalBlock implements JournalPeriod {
  const JournalBlock({
    required this.id,
    required this.name,
    required this.from,
    required this.to,
    this.lessonCount = 0,
    this.isCurrent = false,
  });

  /// `null` for a block without dates: it could not be put among the others.
  static JournalBlock? tryParse(Map<String, dynamic> json) {
    final from = parseDay(json['from']);
    final to = parseDay(json['to']);
    if (from == null || to == null) return null;
    return JournalBlock(
      id: looseInt(json['id']) ?? 0,
      name: trimmedString(json['name']),
      from: from,
      to: to,
      lessonCount: looseInt(json['lessonCount']) ?? 0,
      isCurrent: json['isCurrent'] == true,
    );
  }

  /// Unique inside the group only. Never shown.
  final int id;

  /// Ready text in the language of the request ("Block 1: 1–5 December"), shown as it is.
  final String name;

  @override
  final DateTime from;
  @override
  final DateTime to;
  final int lessonCount;

  /// The block with today's lesson or the nearest one to come, else the last: what the journal
  /// opens on.
  final bool isCurrent;

  @override
  Map<String, dynamic> get query => {'periodId': id};

  @override
  String label(AppLocalizations l10n) => name;

  /// The block's own first or last day: it is a day with a lesson.
  @override
  String stepLabel(AppLocalizations l10n, {required bool last}) =>
      formatDayMonthShort(l10n, last ? to : from);

  @override
  bool operator ==(Object other) =>
      other is JournalBlock &&
      other.id == id &&
      other.name == name &&
      other.from == from &&
      other.to == to &&
      other.lessonCount == lessonCount &&
      other.isCurrent == isCurrent;

  @override
  int get hashCode => Object.hash(id, name, from, to, lessonCount, isCurrent);

  @override
  String toString() => 'JournalBlock($id: $name)';
}
