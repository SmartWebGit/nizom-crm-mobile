/// A teacher to pick in a form: only the id and the full name (`GET /api/Mentor/simple`).
class MentorOption {
  const MentorOption({required this.id, required this.fullName});

  factory MentorOption.fromJson(Map<String, dynamic> json) => MentorOption(
    id: (json['id'] as num?)?.toInt() ?? 0,
    fullName: json['fullName'] as String? ?? '',
  );

  final int id;
  final String fullName;
}
