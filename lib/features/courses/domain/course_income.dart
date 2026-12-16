import 'package:nizom_crm_mobile/core/utils/json_readers.dart';

/// One course's money of a month so far (`GET /api/Course/income-stats`,
/// `nizom-docs/api/course-income-stats.md`): from the 1st to today. The teachers' share is left
/// out on purpose: an Admin gets `null` there (`salary-visibility.md`).
class CourseIncome {
  const CourseIncome({
    required this.courseId,
    required this.isCluster,
    required this.activeGroups,
    required this.students,
    required this.expected,
    required this.actual,
  });

  factory CourseIncome.fromJson(Map<String, dynamic> json) => CourseIncome(
    courseId: looseInt(json['courseId']) ?? 0,
    isCluster: json['isCluster'] == true,
    activeGroups: looseInt(json['activeGroupsCount']) ?? 0,
    students: looseInt(json['totalStudentsCount']) ?? 0,
    expected: looseNum(json['expectedMonthlyIncome']) ?? 0,
    actual: looseNum(json['actualMonthlyIncome']) ?? 0,
  );

  /// The course's id; for a cluster row it is the cluster's id, so [isCluster] tells them apart.
  final int courseId;
  final bool isCluster;

  /// Groups that ran in the month.
  final int activeGroups;

  /// Students counted in those groups, each once.
  final int students;

  /// What they had to pay by today.
  final num expected;

  /// What of it was paid.
  final num actual;
}
