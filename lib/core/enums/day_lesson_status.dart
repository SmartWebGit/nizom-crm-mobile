/// How far today's lesson is filled in by its teacher, the backend's `DashboardLessonStatus`
/// (`nizom-docs/api/dashboard.md`, `today-lessons`). It is about the topic and the homework, not
/// about "held".
enum DayLessonStatus {
  bothMissing(0),
  topicMissing(1),
  homeworkMissing(2),
  inProgress(3),
  notStarted(4),
  filled(5);

  const DayLessonStatus(this.value);

  final int value;

  static DayLessonStatus? fromValue(Object? value) {
    for (final status in values) {
      if (status.value == value) return status;
    }
    return null;
  }

  /// The lesson has passed and the topic, the homework or both are missing.
  bool get isGap =>
      this == bothMissing || this == topicMissing || this == homeworkMissing;
}
