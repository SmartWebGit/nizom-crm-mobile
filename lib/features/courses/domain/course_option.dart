/// A course as `GET /api/Course/simple` returns it: just enough to fill a picker.
class CourseOption {
  const CourseOption({required this.id, required this.name});

  factory CourseOption.fromJson(Map<String, dynamic> json) => CourseOption(
    id: (json['id'] as num?)?.toInt() ?? 0,
    name: json['courseName'] as String? ?? '',
  );

  final int id;
  final String name;
}
