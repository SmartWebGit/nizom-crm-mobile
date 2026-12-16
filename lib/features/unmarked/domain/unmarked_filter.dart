/// The filters of the staff's unmarked lessons, as the web's toolbar: the period of the lesson
/// dates, one group, one teacher. An empty period is the server's own: from the 1st of last month
/// to yesterday (`nizom-docs/api/journal.md` §13.1).
class UnmarkedFilter {
  const UnmarkedFilter({this.from, this.to, this.groupId, this.mentorId});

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
