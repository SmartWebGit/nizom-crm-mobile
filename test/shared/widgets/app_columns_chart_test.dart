import 'package:flutter_test/flutter_test.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/core/utils/format.dart';
import 'package:nizom_crm_mobile/l10n/app_localizations_ru.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_columns_chart.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_columns_plot.dart';
import 'package:nizom_crm_mobile/shared/widgets/time_columns.dart';

import '../../support/test_app.dart';

const _series = [
  (label: 'Доходы', tone: AppTone.success),
  (label: 'Расходы', tone: AppTone.error),
];

const List<ColumnsEntry> _entries = [
  (mark: '1', title: '01.12.2026', values: [1200, 0]),
  (mark: '2', title: '02.12.2026', values: [0, 300]),
];

AppColumnsChart _chart({String? Function(List<num>)? total}) => AppColumnsChart(
  mirrored: true,
  series: _series,
  entries: _entries,
  totalTitle: 'Разница',
  total: total,
  formatValue: formatTjs,
  formatMark: formatAmount,
);

/// Taps the column at [share] of the plot's width; the scale stands on the left of it.
Future<void> _tapColumn(WidgetTester tester, double share) async {
  final plot = tester.getRect(find.byType(AppColumnsPlot));
  await tester.tapAt(
    Offset(plot.left + plot.width * share, plot.top + plot.height / 2),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('income and expense: the difference, and one day after a tap', (
    tester,
  ) async {
    await pumpApp(
      tester,
      _chart(total: (v) => formatSignedTjs(v.first - v.last)),
    );
    expect(find.text('Разница'), findsOneWidget);
    expect(find.text(formatSignedTjs(900)), findsOneWidget);
    expect(find.text('Доходы ${formatTjs(1200)}'), findsOneWidget);
    // The scale goes without the currency.
    expect(find.text(formatAmount(1200)), findsOneWidget);

    await _tapColumn(tester, 0.9);
    expect(find.text('02.12.2026'), findsOneWidget);
    expect(find.text(formatSignedTjs(-300)), findsOneWidget);
    // Both sides keep their line in the legend, a zero too.
    expect(find.text('Доходы ${formatTjs(0)}'), findsOneWidget);

    await _tapColumn(tester, 0.9);
    expect(find.text('Разница'), findsOneWidget);
  });

  testWidgets('no figure beside the heading when it would mislead', (
    tester,
  ) async {
    await pumpApp(tester, _chart(total: (_) => null));
    expect(find.text('Разница'), findsOneWidget);
    expect(find.text(formatTjs(1500)), findsNothing);
  });

  group('time columns', () {
    final l10n = AppLocalizationsRu();
    List<({DateTime day, List<num> values})> days(int count) => [
      for (var i = 0; i < count; i++)
        (day: DateTime(2026, 10, 1 + i), values: [1, 2]),
    ];

    test('a day each for up to two months', () {
      final columns = timeColumns(l10n, days(62));
      expect(columns, hasLength(62));
      expect(columns.first.title, '01.10.2026');
      expect(isDrawnByMonth(62), isFalse);
    });

    test('a month each for a longer period, with the sums', () {
      final columns = timeColumns(l10n, days(92));
      expect(columns.map((c) => c.title), [
        'Октябрь 2026',
        'Ноябрь 2026',
        'Декабрь 2026',
      ]);
      expect(columns.first.values, [31, 62]);
      expect(isDrawnByMonth(92), isTrue);
    });
  });
}
