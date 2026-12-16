import 'package:nizom_crm_mobile/core/utils/date.dart';

/// The lesson dates of one subgroup from tomorrow on, with its time: the part of
/// `GET /api/ClusterGroup/{id}/subgroups/{subgroupId}` the dates sheet starts from
/// (`nizom-docs/api/clusters.md` §11).
class SubgroupSchedule {
  const SubgroupSchedule({
    this.lessonDates = const [],
    this.lessonStartTime,
    this.lessonEndTime,
  });

  factory SubgroupSchedule.fromJson(Map<String, dynamic> json) =>
      SubgroupSchedule(
        lessonDates: [
          for (final value in (json['lessonDates'] as List?) ?? const [])
            ?parseDate(value),
        ],
        lessonStartTime: json['lessonStartTime'] as String?,
        lessonEndTime: json['lessonEndTime'] as String?,
      );

  final List<DateTime> lessonDates;

  /// As the server sends them, `HH:mm:ss`.
  final String? lessonStartTime;
  final String? lessonEndTime;
}
