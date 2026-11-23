/// Kind of lesson; values match the backend's `LessonType` (`nizom-docs/api/journal.md`).
enum LessonType {
  regular(0),
  exam(1),
  test(2),
  practice(3);

  const LessonType(this.value);

  final int value;

  /// Highest grade the mentor may put: 100 for an exam, 10 for any other lesson, as on the web
  /// (`CellEditForm.tsx`: `lessonType === 1 ? 100 : 10`). The API itself accepts 0–100 for both.
  double get maxGrade => this == exam ? 100 : 10;

  /// A missing or unknown value is a regular lesson (the API says "`null` — treat as Regular").
  static LessonType fromValue(Object? value) {
    for (final type in values) {
      if (type.value == value) return type;
    }
    return regular;
  }
}
