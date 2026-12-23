import 'package:nizom_crm_mobile/core/utils/date.dart';

/// The filters of the staff's unmarked lessons, as the web's toolbar: the period of the lesson
/// dates, one group, one teacher. An empty period is the server's own: from the 1st of last month
/// to yesterday (`nizom-docs/api/journal.md` §13.1).
class UnmarkedFilter {
  const UnmarkedFilter({this.from, this.to, this.groupId, this.mentorId});

  /// The filter of a link to the screen (`AppRoutes.unmarkedLessonsOf`); `null` when it has none.
  /// The end of a month that is still going on is left open: the server stops at yesterday itself.
  static UnmarkedFilter? fromLink(Map<String, String> query) {
    final to = query['to'];
    final filter = UnmarkedFilter(
      from: parseDay(query['from']),
      to: isBeforeDushanbeToday(to) ? parseDay(to) : null,
      mentorId: int.tryParse(query['mentorId'] ?? ''),
    );
    return filter.isSet ? filter : null;
  }

  final DateTime? from;
  final DateTime? to;
  final int? groupId;
  final int? mentorId;

  /// Whether anything is picked (then "Reset" shows).
  bool get isSet =>
      from != null || to != null || groupId != null || mentorId != null;

  UnmarkedFilter withFrom(DateTime? value) =>
      UnmarkedFilter(from: value, to: to, groupId: groupId, mentorId: mentorId);

  UnmarkedFilter withTo(DateTime? value) => UnmarkedFilter(
    from: from,
    to: value,
    groupId: groupId,
    mentorId: mentorId,
  );

  UnmarkedFilter withGroup(int? value) =>
      UnmarkedFilter(from: from, to: to, groupId: value, mentorId: mentorId);

  UnmarkedFilter withMentor(int? value) =>
      UnmarkedFilter(from: from, to: to, groupId: groupId, mentorId: value);
}
