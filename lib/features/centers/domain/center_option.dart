/// Lightweight center entry for the SuperAdmin center picker (`GET /api/Center/simple-paginated`).
class CenterOption {
  const CenterOption({required this.id, required this.name});

  factory CenterOption.fromJson(Map<String, dynamic> json) {
    return CenterOption(
      id: (json['id'] as num?)?.toInt() ?? 0,
      name: json['name'] as String? ?? '',
    );
  }

  final int id;
  final String name;
}
