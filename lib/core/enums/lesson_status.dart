/// Whether the lesson took place; values match the backend's `LessonStatus`
/// (`nizom-docs/api/journal.md`, §13).
enum LessonStatus {
  scheduled(0),
  held(1);

  const LessonStatus(this.value);

  final int value;

  /// Anything but `1` is "scheduled": a lesson that is not marked as held has not happened yet.
  static LessonStatus fromValue(Object? value) =>
      value == held.value ? held : scheduled;
}
