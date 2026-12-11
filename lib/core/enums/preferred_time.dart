/// The part of the day an applicant would like to study in, the backend's `PreferredTime`.
enum PreferredTime {
  morning(1),
  afternoon(2),
  evening(3);

  const PreferredTime(this.value);

  final int value;

  static PreferredTime? fromValue(Object? value) {
    for (final time in values) {
      if (time.value == value) return time;
    }
    return null;
  }
}
