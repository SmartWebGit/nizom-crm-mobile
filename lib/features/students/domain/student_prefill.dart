/// What is already known of a person who is about to become a student (from their application), to
/// open "New student" with it filled in.
class StudentPrefill {
  const StudentPrefill({required this.fullName, this.phone, this.parentPhone});

  final String fullName;
  final String? phone;
  final String? parentPhone;
}
