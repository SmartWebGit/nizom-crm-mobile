import 'package:nizom_crm_mobile/core/config/env.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';

/// A student in the group, from `GET /api/StudentGroup/group/{groupId}` (`data[]` is a
/// membership: `{ id, groupId, student: { id, fullName, imagePath, joinedDate, ... }, isLeft,
/// joinDate, ... }`, as `StudentGroup` in the web's `types/studentGroup.ts`). Only the fields the
/// group screen shows; phone and finances are left out on purpose.
class GroupStudent {
  const GroupStudent({
    required this.studentId,
    required this.fullName,
    this.imageUrl,
    this.joinDate,
    this.isLeft = false,
  });

  factory GroupStudent.fromJson(Map<String, dynamic> json) {
    final student = json['student'];
    final map = student is Map<String, dynamic> ? student : const {};
    return GroupStudent(
      studentId: (map['id'] as num?)?.toInt() ?? 0,
      fullName: map['fullName'] as String? ?? '',
      imageUrl: Env.fileUrl(_nonEmpty(map['imagePath'])),
      joinDate: parseDate(json['joinDate'] ?? map['joinedDate']),
      isLeft: json['isLeft'] as bool? ?? false,
    );
  }

  /// Matches `studentId` of the journal; never shown.
  final int studentId;
  final String fullName;
  final String? imageUrl;

  /// The day the student joined this group.
  final DateTime? joinDate;
  final bool isLeft;
}

/// A student who left the group, from `GET /api/StudentGroup/group/{groupId}/left-students`
/// (`data[]`: `{ studentId, fullName, imagePath, leftReason, leftDate, ... }`, `LeftStudent` on
/// the web). `leftReason` comes only to those who may see it.
class LeftGroupStudent {
  const LeftGroupStudent({
    required this.studentId,
    required this.fullName,
    this.imageUrl,
    this.leftDate,
    this.leftReason,
  });

  factory LeftGroupStudent.fromJson(Map<String, dynamic> json) =>
      LeftGroupStudent(
        studentId: (json['studentId'] as num?)?.toInt() ?? 0,
        fullName: json['fullName'] as String? ?? '',
        imageUrl: Env.fileUrl(_nonEmpty(json['imagePath'])),
        leftDate: parseDate(json['leftDate']),
        leftReason: _nonEmpty(json['leftReason']),
      );

  final int studentId;
  final String fullName;
  final String? imageUrl;
  final DateTime? leftDate;
  final String? leftReason;
}

String? _nonEmpty(Object? value) {
  if (value is! String) return null;
  return value.trim().isEmpty ? null : value;
}
