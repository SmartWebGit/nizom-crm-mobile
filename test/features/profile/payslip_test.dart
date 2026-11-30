import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nizom_crm_mobile/core/enums/payroll_status.dart';
import 'package:nizom_crm_mobile/core/theme/app_theme.dart';
import 'package:nizom_crm_mobile/core/utils/format.dart';
import 'package:nizom_crm_mobile/features/profile/data/payslip_pdf.dart';
import 'package:nizom_crm_mobile/features/profile/domain/payslip.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/providers/user_profile_provider.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/screens/payslip_screen.dart';
import 'package:nizom_crm_mobile/l10n/app_localizations.dart';
import 'package:nizom_crm_mobile/l10n/app_localizations_ru.dart';
import 'package:nizom_crm_mobile/l10n/app_localizations_tg.dart';

/// The example of `nizom-docs/api/payroll-payslip.md` §2.2.
Payslip fixturePayslip({bool isFinal = true}) => Payslip.fromJson({
  'recordId': 1,
  'fullName': 'Мадина Саидова',
  'personKind': 'Учитель',
  'centerName': 'Филиал Ҷанубӣ',
  'month': 8,
  'year': 2026,
  'period': '08.2026',
  'status': 2,
  'statusDisplay': 'Утверждено',
  'isFinal': isFinal,
  'approvedDate': '2026-09-03T10:15:00Z',
  'paidDate': null,
  'plannedWorkDays': 4,
  'workedDays': 4,
  'accruals': [
    {'title': 'Оклад', 'details': 'за месяц', 'amount': 3000, 'note': null},
    {
      'title': 'Процент, «Мат-1»',
      'details': '20% от 2000',
      'amount': 300,
      'note': 'исправлено (посчитано 400): студент ушёл в середине месяца',
    },
    {
      'title': 'Замена в субботу',
      'details': null,
      'amount': 150,
      'note': 'вёл чужую группу',
    },
  ],
  'accrualsTotal': 3450,
  'deductions': [
    {'title': 'Штраф', 'details': null, 'amount': 100, 'note': 'опоздания'},
  ],
  'deductionsTotal': 100,
  'netAmount': 3350,
  'summaryText': 'Начислено 3450, удержано 100, к выплате 3350',
});

void main() {
  test('parses the payslip of the doc', () {
    final payslip = fixturePayslip();
    expect(payslip.accruals, hasLength(3));
    expect(payslip.accruals[1].note, startsWith('исправлено'));
    expect(payslip.deductionsTotal, 100);
    expect(payslip.netAmount, 3350);
    expect(payslip.paidDate, isNull);
    expect(payslip.status, PayrollStatus.approved);
    expect(PayrollStatus.calculated.hasPayslip, isFalse);
    expect(PayrollStatus.approved.hasPayslip, isTrue);
    expect(PayrollStatus.paid.hasPayslip, isTrue);
  });

  testWidgets('builds a PDF with Russian and Tajik text', (tester) async {
    final bytes = await tester.runAsync(
      () => PayslipPdf.build(
        fixturePayslip(isFinal: false),
        AppLocalizationsTg(),
      ),
    );
    expect(bytes, isNotNull);
    expect(String.fromCharCodes(bytes!.take(4)), '%PDF');
    expect(PayslipPdf.fileName(fixturePayslip()), 'payslip-2026-08.pdf');
  });

  testWidgets(
    'the screen shows the sum to be paid, the lines and "Download PDF"',
    (tester) async {
      final l10n = AppLocalizationsRu();
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            mentorPayslipProvider(1)
                .overrideWith((ref) async => fixturePayslip()),
          ],
          child: MaterialApp(
            theme: AppTheme.light,
            locale: const Locale('ru'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: const PayslipScreen(recordId: 1),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Август 2026'), findsOneWidget);
      expect(find.text(formatTjs(3350)), findsOneWidget);
      expect(find.text('Оклад'), findsOneWidget);
      expect(find.text('−${formatTjs(100)}'), findsOneWidget);
      expect(find.text('+${formatTjs(3000)}'), findsOneWidget);
      expect(find.text(l10n.payslipDownloadPdf), findsOneWidget);
    },
  );
}
