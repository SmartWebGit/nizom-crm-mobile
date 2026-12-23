/// The lesson days picked for a subgroup and who teaches on them. A new day that is not in
/// [mentorByDate] is "auto": the server gives it to a mentor of the team, evenly over the month
/// (`nizom-docs/api/clusters.md` §3). Days are calendar days, no time.
///
/// Days are picked with a mentor "in hand" (`mentorId`); with nobody in hand a tap only adds a day
/// or drops it, whoever teaches then.
class LessonDatesPick {
  const LessonDatesPick({this.dates = const {}, this.mentorByDate = const {}});

  final Set<DateTime> dates;
  final Map<DateTime, int> mentorByDate;

  /// The days in calendar order.
  List<DateTime> get sorted => dates.toList()..sort();

  /// How many days [mentorId] has; `null` counts the "auto" ones.
  int countOf(int? mentorId) =>
      dates.where((day) => mentorByDate[day] == mentorId).length;

  /// Whether a tap with [mentorId] in hand would drop [day].
  bool has(DateTime day, int? mentorId) =>
      dates.contains(day) &&
      (mentorId == null || mentorByDate[day] == mentorId);

  /// One tap on [day]: a free day is added, a day of somebody else goes to [mentorId], one's own is
  /// dropped.
  LessonDatesPick toggle(DateTime day, int? mentorId) =>
      has(day, mentorId) ? without([day]) : withAll([day], mentorId);

  LessonDatesPick withAll(Iterable<DateTime> days, int? mentorId) =>
      LessonDatesPick(
        dates: {...dates, ...days},
        mentorByDate: {
          ...mentorByDate,
          if (mentorId != null)
            for (final day in days) day: mentorId,
        },
      );

  LessonDatesPick without(Iterable<DateTime> days) {
    final gone = days.toSet();
    return LessonDatesPick(
      dates: dates.difference(gone),
      mentorByDate: {
        for (final entry in mentorByDate.entries)
          if (!gone.contains(entry.key)) entry.key: entry.value,
      },
    );
  }
}
