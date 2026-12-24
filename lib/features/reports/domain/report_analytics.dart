import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/core/utils/json_readers.dart';
import 'package:nizom_crm_mobile/features/reports/domain/report_query.dart';
import 'package:nizom_crm_mobile/features/reports/domain/report_run.dart';

/// A figure of the analytics beside the same figure of the period before.
class AnalyticsCard {
  const AnalyticsCard({
    required this.figure,
    this.previousValue,
    this.deltaPercent,
    this.link,
  });

  final ReportFigure figure;
  final Object? previousValue;

  /// `null` when the period before had 0 or nothing.
  final num? deltaPercent;

  /// The report with the rows behind the figure.
  final ReportLink? link;

  factory AnalyticsCard.fromJson(Map<String, dynamic> json) => AnalyticsCard(
    figure: ReportFigure.fromJson(json),
    previousValue: json['previousValue'],
    deltaPercent: looseNum(json['deltaPercent']),
    link: ReportLink.fromJson(json['link']),
  );
}

/// One line of a chart: a label (a day, a month, a category) and its value per series.
class AnalyticsPoint {
  const AnalyticsPoint({required this.label, required this.values});

  final String label;
  final Map<String, num> values;

  factory AnalyticsPoint.fromJson(Map<String, dynamic> json) => AnalyticsPoint(
    label: trimmedString(json['label']),
    values: {
      for (final entry in (jsonObject(json['values']) ?? const {}).entries)
        entry.key: ?looseNum(entry.value),
    },
  );
}

/// A series of a chart (`income`, `expense`).
class AnalyticsSeries {
  const AnalyticsSeries({required this.key, required this.title});

  final String key;
  final String title;
}

/// A chart of the analytics: `cashFlow` (by day or month), `expenseByCategory`, `incomeByMethod`.
class AnalyticsChart {
  const AnalyticsChart({
    required this.key,
    required this.title,
    required this.series,
    required this.points,
  });

  final String key;
  final String title;
  final List<AnalyticsSeries> series;
  final List<AnalyticsPoint> points;

  /// Income and expense over time; the other charts have one value per category.
  bool get isCashFlow => key == 'cashFlow';

  /// No money moved: there is nothing to draw.
  bool get isEmpty =>
      series.isEmpty ||
      points.every((point) => point.values.values.every((value) => value == 0));

  factory AnalyticsChart.fromJson(Map<String, dynamic> json) => AnalyticsChart(
    key: trimmedString(json['key']),
    title: trimmedString(json['title']),
    series: [
      for (final item in json['series'] as List? ?? const [])
        if (item is Map<String, dynamic>)
          AnalyticsSeries(
            key: trimmedString(item['key']),
            title: trimmedString(item['title']),
          ),
    ],
    points: [
      for (final item in json['points'] as List? ?? const [])
        if (item is Map<String, dynamic>) AnalyticsPoint.fromJson(item),
    ],
  );
}

/// `GET /api/Reports/analytics` (`nizom-docs/api/reports.md`, "Аналитика"): the period's figures
/// against the period before, and the money charts.
class ReportAnalytics {
  const ReportAnalytics({
    required this.cards,
    required this.charts,
    this.from,
    this.to,
    this.previousFrom,
    this.previousTo,
    this.notice,
  });

  /// The longest period the server counts (`nizom-docs/api/reports.md`).
  static const maxDays = 92;

  final DateTime? from;
  final DateTime? to;
  final DateTime? previousFrom;
  final DateTime? previousTo;
  final String? notice;
  final List<AnalyticsCard> cards;
  final List<AnalyticsChart> charts;

  AnalyticsChart? chart(String key) =>
      charts.where((chart) => chart.key == key).firstOrNull;

  AnalyticsCard? card(String key) =>
      cards.where((card) => card.figure.key == key).firstOrNull;

  factory ReportAnalytics.fromJson(Map<String, dynamic> json) =>
      ReportAnalytics(
        from: parseDate(json['from']),
        to: parseDate(json['to']),
        previousFrom: parseDate(json['previousFrom']),
        previousTo: parseDate(json['previousTo']),
        notice: nonEmptyString(json['notice']),
        cards: [
          for (final item in json['cards'] as List? ?? const [])
            if (item is Map<String, dynamic>) AnalyticsCard.fromJson(item),
        ],
        charts: [
          for (final item in json['charts'] as List? ?? const [])
            if (item is Map<String, dynamic>) AnalyticsChart.fromJson(item),
        ],
      );
}
