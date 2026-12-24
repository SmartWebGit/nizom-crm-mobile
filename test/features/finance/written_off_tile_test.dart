import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/navigation/app_modules.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/core/utils/format.dart';
import 'package:nizom_crm_mobile/features/finance/domain/monthly_report.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/widgets/monthly_report_view.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/widgets/written_off_tile.dart';
import 'package:nizom_crm_mobile/l10n/app_localizations_ru.dart';

import '../../support/routed_app.dart';

final _l10n = AppLocalizationsRu();

/// The month report with three forgiven months of 900 TJS, for [month].
Future<List<OpenedRoute>> _pump(WidgetTester tester, DateTime month) async {
  await tester.binding.setSurfaceSize(const Size(400, 2400));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  return pumpRoutedApp(
    tester,
    SingleChildScrollView(
      child: MonthlyReportView(
        report: MonthlyReport.fromJson(const {
          'writtenOff': {'amount': 900, 'count': 3},
        }),
        month: month,
      ),
    ),
  );
}

void main() {
  testWidgets('the month report leads to the write-offs of the whole month', (
    tester,
  ) async {
    final opened = await _pump(tester, DateTime(2026, 11));
    expect(find.text('${_l10n.writtenOffTitle} · 3'), findsOneWidget);
    expect(find.text(formatTjs(900)), findsOneWidget);

    await tester.tap(find.byType(WrittenOffTile));
    await tester.pumpAndSettle();
    expect(
      opened.single.location,
      '${AppRoutes.debtWriteOffs}?from=2026-11-01&to=2026-11-30',
    );
  });

  testWidgets('this month goes up to today, no days ahead', (tester) async {
    final now = dushanbeNow();
    final opened = await _pump(tester, DateTime(now.year, now.month));
    await tester.tap(find.byType(WrittenOffTile));
    await tester.pumpAndSettle();
    expect(opened.single.location, endsWith('&to=${dushanbeToday()}'));
  });
}
