import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/enums/sound_level.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_sounds.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/features/classrooms/presentation/providers/classrooms_providers.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/providers/finance_reports_providers.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_calendar_key.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_period_stepper.dart';

import '../../support/test_app.dart';

void main() {
  late DateTime value;

  Widget monthStepper({bool Function(DateTime)? isAllowed}) => StatefulBuilder(
    builder: (context, setState) => AppPeriodStepper.month(
      value: value,
      isAllowed: isAllowed,
      onChanged: (month) => setState(() => value = month),
    ),
  );

  testWidgets('the arrows step a month and stop at this month', (tester) async {
    final now = dushanbeNow();
    value = DateTime(now.year, now.month);
    await pumpApp(tester, monthStepper());

    await tester.tap(find.byTooltip('Вперёд'));
    await tester.pumpAndSettle();
    expect(value, DateTime(now.year, now.month));

    await tester.tap(find.byTooltip('Назад'));
    await tester.pumpAndSettle();
    expect(value, DateTime(now.year, now.month - 1));
    expect(
      find.text(
        formatMonthYear(
          tester.element(find.byType(AppPeriodStepper)).l10n,
          value.month,
          value.year,
        ),
      ),
      findsOneWidget,
    );
  });

  testWidgets('a tap on the month opens the months; a far one is two taps', (
    tester,
  ) async {
    value = DateTime(2026, 3);
    await pumpApp(tester, monthStepper());

    await tester.tap(find.text('Март 2026'));
    await tester.pumpAndSettle();
    expect(find.text('Выберите месяц'), findsOneWidget);
    await tester.tap(find.byTooltip('Предыдущий год'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Октябрь'));
    await tester.pumpAndSettle();

    expect(value, DateTime(2025, 10));
    expect(find.byType(BottomSheet), findsNothing);
  });

  testWidgets('with isAllowed the arrows skip the months not allowed', (
    tester,
  ) async {
    value = DateTime(2025, 6);
    final allowed = {DateTime(2025, 2), DateTime(2025, 6), DateTime(2025, 9)};
    await pumpApp(tester, monthStepper(isAllowed: allowed.contains));

    await tester.tap(find.byTooltip('Назад'));
    await tester.pumpAndSettle();
    expect(value, DateTime(2025, 2));
    await tester.tap(find.byTooltip('Вперёд'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Вперёд'));
    await tester.pumpAndSettle();
    expect(value, DateTime(2025, 9));

    await tester.tap(find.text('Сентябрь 2025'));
    await tester.pumpAndSettle();
    final may = tester.widget<AppCalendarKey>(
      find.ancestor(
        of: find.text('Май'),
        matching: find.byType(AppCalendarKey),
      ),
    );
    expect(may.enabled, isFalse);
  });

  testWidgets('a day: the calendar sheet picks any day up to today', (
    tester,
  ) async {
    value = DateTime(2026, 11, 20);
    await pumpApp(
      tester,
      StatefulBuilder(
        builder: (context, setState) => AppPeriodStepper.day(
          value: value,
          onChanged: (day) => setState(() => value = day),
        ),
      ),
    );

    await tester.tap(find.text('20.11.2026'));
    await tester.pumpAndSettle();
    expect(find.text('Выберите день'), findsOneWidget);
    await tester.tap(find.text('3'));
    await tester.pumpAndSettle();
    expect(value, DateTime(2026, 11, 3));
  });

  testWidgets('a step plays "step"', (tester) async {
    final played = AppSounds.debugPlayed = [];
    AppSounds.level = SoundLevel.all;
    addTearDown(() {
      AppSounds.debugPlayed = null;
      AppSounds.level = SoundLevel.off;
    });
    value = DateTime(2025, 6);
    await pumpApp(tester, monthStepper());

    await tester.tap(find.byTooltip('Назад'));
    await tester.pumpAndSettle();
    expect(played, ['progress-step']);
  });

  group('pick', () {
    test('a month controller never goes past this month', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      final now = dushanbeNow();
      final controller = container.read(reportMonthProvider.notifier);

      controller.pick(DateTime(2024, 5, 17));
      expect(container.read(reportMonthProvider), DateTime(2024, 5));
      controller.pick(DateTime(now.year + 1, 1));
      expect(container.read(reportMonthProvider), DateTime(2024, 5));
    });

    test('the cash day never goes past today; a classroom day may', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      final today = parseDate(dushanbeToday())!;
      final tomorrow = DateTime(today.year, today.month, today.day + 1);

      container.read(cashDayProvider.notifier).pick(tomorrow);
      expect(container.read(cashDayProvider), today);
      container.read(classroomDayProvider.notifier).pick(tomorrow);
      expect(container.read(classroomDayProvider), tomorrow);
    });
  });
}
