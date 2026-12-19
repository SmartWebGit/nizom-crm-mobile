import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/features/finance/domain/finance_period.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/widgets/finance_period_chip.dart';

import '../../support/test_app.dart';

void main() {
  final march = FinancePeriod.custom(
    from: DateTime(2025, 3, 2),
    to: DateTime(2025, 3, 4),
  );
  late FinancePeriod? picked;

  setUp(() => picked = null);

  Widget chip({
    FinancePeriod? value,
    int maxDays = FinancePeriodChip.defaultMaxDays,
  }) => FinancePeriodChip(
    value: value ?? march,
    maxDays: maxDays,
    onChanged: (period) => picked = period,
  );

  /// Opens the chip's list, picks «Custom period» and taps two days of the March calendar.
  Future<void> pickDays(WidgetTester tester, String from, String to) async {
    await tester.tap(find.byType(FinancePeriodChip));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Свой период'));
    await tester.pumpAndSettle();
    await tester.tap(find.text(from));
    await tester.pumpAndSettle();
    await tester.tap(find.text(to));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Готово'));
    await tester.pumpAndSettle();
  }

  testWidgets('a custom period reads as its days on the chip', (tester) async {
    await pumpApp(tester, chip());
    expect(find.text('02.03.2025 — 04.03.2025'), findsOneWidget);
  });

  testWidgets('a quick pick reads as its name', (tester) async {
    await pumpApp(tester, chip(value: FinancePeriod.lastMonth));
    expect(find.text('Прошлый месяц'), findsOneWidget);
  });

  testWidgets('«Custom period» hands back the days picked in the calendar', (
    tester,
  ) async {
    await pumpApp(tester, chip());
    await pickDays(tester, '10', '17');

    expect(picked, isNotNull);
    expect(picked!.isCustom, isTrue);
    expect(picked!.range().from, DateTime(2025, 3, 10));
    expect(picked!.range().to, DateTime(2025, 3, 17));
  });

  testWidgets('a period longer than the limit is refused with a hint', (
    tester,
  ) async {
    await pumpApp(tester, chip(maxDays: 5));
    await pickDays(tester, '10', '17');

    expect(picked, isNull);
    expect(find.text('Период длиннее 5 дн. выбрать нельзя'), findsOneWidget);
  });

  testWidgets('a period of exactly the limit goes through', (tester) async {
    await pumpApp(tester, chip(maxDays: 8));
    await pickDays(tester, '10', '17');

    expect(picked?.days(), 8);
  });
}
