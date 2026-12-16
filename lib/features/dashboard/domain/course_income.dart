import 'package:nizom_crm_mobile/core/utils/json_readers.dart';

/// One course (or cluster) in a month (`GET /api/Course/income-stats`,
/// `nizom-docs/api/course-income-stats.md`): what the students owed and paid, from the 1st to
/// today (a past month whole). An Admin gets no salary: [salary] and [net] are `null` then.
class CourseIncome {
  const CourseIncome({
    required this.name,
    required this.isCluster,
    required this.groups,
    required this.students,
    required this.expected,
    required this.paid,
    this.salary,
    this.net,
  });

  final String name;
  final bool isCluster;
  final int groups;
  final int students;
  final num expected;
  final num paid;
  final num? salary;
  final num? net;

  factory CourseIncome.fromJson(Map<String, dynamic> json) => CourseIncome(
    name: trimmedString(json['courseName']),
    isCluster: json['isCluster'] == true,
    groups: looseInt(json['activeGroupsCount']) ?? 0,
    students: looseInt(json['totalStudentsCount']) ?? 0,
    expected: looseNum(json['expectedMonthlyIncome']) ?? 0,
    paid: looseNum(json['actualMonthlyIncome']) ?? 0,
    salary: looseNum(json['mentorSalaryExpense']),
    net: looseNum(json['netIncome']),
  );
}
