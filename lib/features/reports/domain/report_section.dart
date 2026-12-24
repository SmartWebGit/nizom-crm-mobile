import 'package:nizom_crm_mobile/features/reports/domain/report_catalog.dart';

/// A section of the catalog with its reports, both in the server's order.
class ReportSection {
  const ReportSection({
    required this.key,
    required this.title,
    required this.reports,
  });

  final String key;
  final String title;
  final List<ReportDef> reports;

  /// [reports] by section, the sections in the order they first come.
  static List<ReportSection> of(List<ReportDef> reports) {
    final sections = <String, ReportSection>{};
    for (final report in reports) {
      (sections[report.section] ??= ReportSection(
        key: report.section,
        title: report.sectionTitle.isEmpty
            ? report.section
            : report.sectionTitle,
        reports: [],
      )).reports.add(report);
    }
    return sections.values.toList();
  }
}
