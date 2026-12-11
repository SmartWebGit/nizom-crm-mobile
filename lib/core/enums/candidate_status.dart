/// Where an application (a candidate's form) stands, the backend's `CandidateStatus`
/// (`nizom-docs/api/leads-candidates.md`). Numbered from 1. Any status may follow any other.
enum CandidateStatus {
  fresh(1),
  contacted(2),
  trial(3),
  converted(4),
  rejected(5);

  const CandidateStatus(this.value);

  final int value;

  static CandidateStatus? fromValue(Object? value) {
    for (final status in values) {
      if (status.value == value) return status;
    }
    return null;
  }
}
