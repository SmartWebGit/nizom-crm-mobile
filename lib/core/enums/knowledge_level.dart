/// How much an applicant already knows of the subject, the backend's `KnowledgeLevel`.
enum KnowledgeLevel {
  beginner(1),
  intermediate(2),
  advanced(3);

  const KnowledgeLevel(this.value);

  final int value;

  static KnowledgeLevel? fromValue(Object? value) {
    for (final level in values) {
      if (level.value == value) return level;
    }
    return null;
  }
}
