import 'package:nizom_crm_mobile/core/utils/json_readers.dart';
import 'package:nizom_crm_mobile/features/reports/domain/report_query.dart';
import 'package:nizom_crm_mobile/features/reports/domain/report_run.dart';

/// One point of "Needs attention" (`GET /api/Reports/attention`, `nizom-docs/api/reports.md`):
/// old debts, absences in a row, small groups... Empty points do not come.
class AttentionItem {
  const AttentionItem({
    required this.key,
    required this.title,
    required this.critical,
    required this.count,
    required this.valueType,
    this.value,
    this.link,
  });

  /// Keys of points that the staff home shows in blocks of their own.
  static const lessonsNotHeld = 'lessonsNotHeld';
  static const newCandidates = 'newCandidates';

  final String key;
  final String title;

  /// `severity: critical`; otherwise a warning.
  final bool critical;
  final int count;
  final ReportValueType valueType;

  /// A sum of money, a percent, or nothing.
  final num? value;

  /// The report with the same rows.
  final ReportLink? link;

  factory AttentionItem.fromJson(Map<String, dynamic> json) => AttentionItem(
    key: trimmedString(json['key']),
    title: trimmedString(json['title']),
    critical: json['severity'] == 'critical',
    count: looseInt(json['count']) ?? 0,
    valueType: ReportValueType.parse(json['valueType']),
    value: looseNum(json['value']),
    link: ReportLink.fromJson(json['link']),
  );

  /// `data` of the answer: its items, critical first (the server's order).
  static List<AttentionItem> listFromJson(Map<String, dynamic> data) => [
    for (final item in data['items'] as List? ?? const [])
      if (item is Map<String, dynamic>) AttentionItem.fromJson(item),
  ];
}
