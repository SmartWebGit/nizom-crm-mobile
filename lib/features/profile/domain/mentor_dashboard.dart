import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/features/groups/domain/group_status.dart';

class MentorDashboardStats {
  const MentorDashboardStats({
    required this.totalStudents,
    required this.activeGroups,
    required this.completedLessons,
    this.averageRating,
  });

  factory MentorDashboardStats.fromJson(Map<String, dynamic> json) {
    return MentorDashboardStats(
      totalStudents: (json['totalStudents'] as num?)?.toInt() ?? 0,
      activeGroups: (json['activeGroups'] as num?)?.toInt() ?? 0,
      completedLessons: (json['completedLessons'] as num?)?.toInt() ?? 0,
      averageRating: (json['averageRating'] as num?)?.toDouble(),
    );
  }

  final int totalStudents;
  final int activeGroups;
  final int completedLessons;
  final double? averageRating;
}

class MentorDashboardGroup {
  const MentorDashboardGroup({
    required this.groupId,
    required this.groupName,
    required this.courseName,
    required this.lessonDays,
    required this.startTime,
    required this.endTime,
    required this.studentCount,
    this.status,
    this.classroomName,
  });

  factory MentorDashboardGroup.fromJson(Map<String, dynamic> json) {
    return MentorDashboardGroup(
      groupId: (json['groupId'] as num?)?.toInt() ?? 0,
      groupName: json['groupName'] as String? ?? '',
      courseName: json['courseName'] as String? ?? '',
      lessonDays: json['lessonDays'] as String? ?? '',
      startTime: json['startTime'] as String? ?? '',
      endTime: json['endTime'] as String? ?? '',
      studentCount: (json['studentCount'] as num?)?.toInt() ?? 0,
      status: GroupStatus.fromValue(json['status']),
      classroomName: _nonEmpty(json['classroomName']),
    );
  }

  final int groupId;
  final String groupName;
  final String courseName;
  final String lessonDays;
  final String startTime;
  final String endTime;
  final int studentCount;
  final GroupStatus? status;
  final String? classroomName;
}

class MentorDashboardLesson {
  const MentorDashboardLesson({
    required this.lessonId,
    required this.groupId,
    required this.groupName,
    required this.presentCount,
    required this.absentCount,
    this.topic,
    this.lessonDate,
  });

  factory MentorDashboardLesson.fromJson(Map<String, dynamic> json) {
    return MentorDashboardLesson(
      lessonId: (json['lessonId'] as num?)?.toInt() ?? 0,
      topic: _nonEmpty(json['topic']),
      groupId: (json['groupId'] as num?)?.toInt() ?? 0,
      groupName: json['groupName'] as String? ?? '',
      lessonDate: parseDate(json['lessonDate']),
      presentCount: (json['presentCount'] as num?)?.toInt() ?? 0,
      absentCount: (json['absentCount'] as num?)?.toInt() ?? 0,
    );
  }

  final int lessonId;
  final String? topic;
  final int groupId;
  final String groupName;
  final DateTime? lessonDate;
  final int presentCount;
  final int absentCount;
}

class MentorSalaryItem {
  const MentorSalaryItem({
    required this.payrollRecordId,
    required this.month,
    required this.year,
    required this.amount,
    required this.status,
    this.paidDate,
    this.centerName,
    this.summaryText,
  });

  factory MentorSalaryItem.fromJson(Map<String, dynamic> json) {
    return MentorSalaryItem(
      payrollRecordId:
          (json['payrollRecordId'] as num?)?.toInt() ??
          (json['id'] as num?)?.toInt() ??
          0,
      month: (json['month'] as num?)?.toInt() ?? 1,
      year: (json['year'] as num?)?.toInt() ?? 2026,
      amount: (json['amount'] as num?) ?? (json['netAmount'] as num?) ?? 0,
      status: (json['status'] as num?)?.toInt() ?? 0,
      paidDate: parseDate(json['paidDate']),
      centerName: _nonEmpty(json['centerName']),
      summaryText: _nonEmpty(json['summaryText']),
    );
  }

  final int payrollRecordId;
  final int month;
  final int year;
  final num amount;

  /// `0` = Draft, `1` = Calculated, `2` = Approved, `3` = Paid.
  final int status;
  final DateTime? paidDate;
  final String? centerName;
  final String? summaryText;
}

class MentorScheduleItem {
  const MentorScheduleItem({
    required this.dayOfWeek,
    required this.startTime,
    required this.endTime,
    required this.groupId,
    required this.groupName,
    this.classroomName,
  });

  factory MentorScheduleItem.fromJson(Map<String, dynamic> json) {
    return MentorScheduleItem(
      dayOfWeek: (json['dayOfWeek'] as num?)?.toInt() ?? 1,
      startTime: json['startTime'] as String? ?? '',
      endTime: json['endTime'] as String? ?? '',
      groupId: (json['groupId'] as num?)?.toInt() ?? 0,
      groupName: json['groupName'] as String? ?? '',
      classroomName: _nonEmpty(json['classroomName']),
    );
  }

  final int dayOfWeek;
  final String startTime;
  final String endTime;
  final int groupId;
  final String groupName;
  final String? classroomName;
}

class MentorActivityItem {
  const MentorActivityItem({
    required this.id,
    required this.title,
    this.type = '',
    this.description,
    this.createdAt,
    this.subjectType,
    this.subjectId,
    this.relatedEntityType,
    this.relatedEntityId,
  });

  factory MentorActivityItem.fromJson(Map<String, dynamic> json) {
    return MentorActivityItem(
      id: (json['id'] as num?)?.toInt() ?? 0,
      type: json['type'] as String? ?? '',
      title: json['title'] as String? ?? '',
      description: _nonEmpty(json['description']),
      createdAt: parseDate(json['createdAt']),
      subjectType: _nonEmpty(json['subjectType']),
      subjectId: (json['subjectId'] as num?)?.toInt(),
      relatedEntityType: _nonEmpty(json['relatedEntityType']),
      relatedEntityId: (json['relatedEntityId'] as num?)?.toInt(),
    );
  }

  final int id;
  final String type;
  final String title;
  final String? description;
  final DateTime? createdAt;
  final String? subjectType;
  final int? subjectId;
  final String? relatedEntityType;
  final int? relatedEntityId;

  /// Money events (`wallet_topup`, `group_charge_*`, `debt_catchup_charge`, `*_discount_*`,
  /// `zero_payment_completed`, `transaction_reversed`; `nizom-docs/api/activities.md`). They are
  /// about students' wallets, not about a mentor's work, so the mentor feed does not show them.
  bool get isMoneyEvent =>
      _moneyTypeMarkers.any((marker) => type.contains(marker));
}

const _moneyTypeMarkers = <String>[
  'wallet_',
  'charge',
  'debt_',
  'discount',
  'zero_payment',
  'transaction_',
];

/// `GET /api/Mentor/dashboard`
class MentorDashboard {
  const MentorDashboard({
    this.stats = const MentorDashboardStats(
      totalStudents: 0,
      activeGroups: 0,
      completedLessons: 0,
    ),
    this.groups = const [],
    this.recentLessons = const [],
    this.salaryHistory = const [],
    this.totalPaid = 0,
    this.weeklySchedule = const [],
    this.recentActivities = const [],
  });

  factory MentorDashboard.fromJson(Map<String, dynamic> json) {
    final statsJson = json['stats'] as Map<String, dynamic>? ?? const {};
    return MentorDashboard(
      stats: MentorDashboardStats.fromJson(statsJson),
      groups: _parseList(json['groups'], MentorDashboardGroup.fromJson),
      recentLessons: _parseList(
        json['recentLessons'],
        MentorDashboardLesson.fromJson,
      ),
      salaryHistory: _parseList(
        json['salaryHistory'],
        MentorSalaryItem.fromJson,
      ),
      totalPaid: (json['totalPaid'] as num?) ?? 0,
      weeklySchedule: _parseList(
        json['weeklySchedule'],
        MentorScheduleItem.fromJson,
      ),
      recentActivities: _parseList(
        json['recentActivities'],
        MentorActivityItem.fromJson,
      ),
    );
  }

  final MentorDashboardStats stats;
  final List<MentorDashboardGroup> groups;
  final List<MentorDashboardLesson> recentLessons;
  final List<MentorSalaryItem> salaryHistory;
  final num totalPaid;
  final List<MentorScheduleItem> weeklySchedule;
  final List<MentorActivityItem> recentActivities;
}

List<T> _parseList<T>(
  Object? raw,
  T Function(Map<String, dynamic> json) parser,
) {
  if (raw is! List) return const [];
  return raw.whereType<Map<String, dynamic>>().map(parser).toList();
}

String? _nonEmpty(Object? value) {
  if (value is! String) return null;
  return value.trim().isEmpty ? null : value.trim();
}
