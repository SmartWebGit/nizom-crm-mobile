import 'package:nizom_crm_mobile/features/reports/domain/report_analytics.dart';

/// Whether it is good when a figure grows.
enum FigureGrowth {
  good,
  bad,
  neutral;

  /// What a change by [delta] means: `true` good, `false` bad, `null` neither.
  bool? isGood(num delta) =>
      delta == 0 || this == neutral ? null : (delta > 0) == (this == good);
}

/// The groups the analytics cards stand in (web `configs/overview.ts`), each with its figures and
/// which way is good for them. A figure the server adds later stands in [other] with a neutral
/// change until it is listed here.
enum AnalyticsGroup {
  money({
    'cashIncome': FigureGrowth.good,
    'expense': FigureGrowth.bad,
    'net': FigureGrowth.good,
    'salary': FigureGrowth.neutral,
  }),
  payments({
    'tuitionPaid': FigureGrowth.good,
    'expectedAmount': FigureGrowth.neutral,
    'balance': FigureGrowth.bad,
    'debtorsCount': FigureGrowth.bad,
    'collectionRate': FigureGrowth.good,
  }),
  students({
    'joined': FigureGrowth.good,
    'left': FigureGrowth.bad,
    'removed': FigureGrowth.bad,
    'percent': FigureGrowth.good,
  }),
  leads({'count': FigureGrowth.good, 'conversion': FigureGrowth.good}),
  other({});

  const AnalyticsGroup(this._figures);

  final Map<String, FigureGrowth> _figures;

  FigureGrowth growthOf(String figureKey) =>
      _figures[figureKey] ?? FigureGrowth.neutral;

  static AnalyticsGroup of(String figureKey) => values.firstWhere(
    (group) => group._figures.containsKey(figureKey),
    orElse: () => other,
  );

  /// [cards] by group in the groups' order; a group without a card (an Admin sees no salary) is
  /// left out.
  static List<({AnalyticsGroup group, List<AnalyticsCard> cards})> split(
    List<AnalyticsCard> cards,
  ) => [
    for (final group in values)
      if ([
            for (final card in cards)
              if (of(card.figure.key) == group) card,
          ]
          case final own when own.isNotEmpty)
        (group: group, cards: own),
  ];
}
