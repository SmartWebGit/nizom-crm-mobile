import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/enums/payroll_status.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/network/api_exception.dart';
import 'package:nizom_crm_mobile/core/network/api_exception_l10n.dart';
import 'package:nizom_crm_mobile/core/theme/app_theme.dart';
import 'package:nizom_crm_mobile/core/utils/format.dart';
import 'package:nizom_crm_mobile/features/profile/data/user_repository.dart';
import 'package:nizom_crm_mobile/features/profile/domain/payslip.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/providers/payslip_pdf_provider.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/providers/user_profile_provider.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/screens/payslip_screen.dart';
import 'package:nizom_crm_mobile/l10n/app_localizations.dart';
import 'package:nizom_crm_mobile/l10n/app_localizations_ru.dart';

import '../../support/fake_http_adapter.dart';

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

  test('the shared PDF is named by the month, not by the person', () {
    expect(fixturePayslip().pdfFileName, 'payslip-2026-08.pdf');
  });

  group('myPayslipPdf', () {
    test('downloads the server PDF as bytes', () async {
      final adapter = FakeHttpAdapter(
        (_) async => ResponseBody.fromBytes(
          [0x25, 0x50, 0x44, 0x46],
          200,
          headers: {
            Headers.contentTypeHeader: ['application/pdf'],
          },
        ),
      );
      final bytes = await UserRepository(fakeDio(adapter)).myPayslipPdf(7);

      expect(String.fromCharCodes(bytes), '%PDF');
      final request = adapter.requests.single;
      expect(request.path, '/MyPayroll/records/7/payslip/pdf');
      expect(request.responseType, ResponseType.bytes);
    });

    test('an empty file is an error, not an empty PDF', () async {
      final adapter = FakeHttpAdapter(
        (_) async => ResponseBody.fromBytes(const [], 200),
      );
      await expectLater(
        UserRepository(fakeDio(adapter)).myPayslipPdf(7),
        throwsA(
          isA<ApiException>().having(
            (e) => e.kind,
            'kind',
            ApiErrorKind.unknown,
          ),
        ),
      );
    });

    test('a month without a payslip is the server 404', () async {
      final adapter = FakeHttpAdapter.json({'message': 'x'}, statusCode: 404);
      await expectLater(
        UserRepository(fakeDio(adapter)).myPayslipPdf(7),
        throwsA(
          isA<ApiException>().having(
            (e) => e.kind,
            'kind',
            ApiErrorKind.notFound,
          ),
        ),
      );
    });
  });

  testWidgets(
    '"Download PDF" asks the server for this record; a failure is a toast',
    (tester) async {
      final asked = <int>[];
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            mentorPayslipProvider(1)
                .overrideWith((ref) async => fixturePayslip()),
            payslipPdfLoaderProvider.overrideWithValue((id) async {
              asked.add(id);
              throw const ApiException(kind: ApiErrorKind.noConnection);
            }),
          ],
          child: MaterialApp(
            theme: AppTheme.light,
            locale: const Locale('ru'),
            localizationsDelegates: AppLocales.delegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: const PayslipScreen(recordId: 1),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text(AppLocalizationsRu().payslipDownloadPdf));
      await tester.pump();

      expect(asked, [fixturePayslip().recordId]);
      expect(
        find.text(
          errorMessage(
            AppLocalizationsRu(),
            const ApiException(kind: ApiErrorKind.noConnection),
          ),
        ),
        findsOneWidget,
      );
      await tester.pump(const Duration(seconds: 3));
    },
  );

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
            localizationsDelegates: AppLocales.delegates,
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

  testWidgets('a payslip that failed to load still has "back"', (tester) async {
    final l10n = AppLocalizationsRu();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          mentorPayslipProvider(1).overrideWith(
            (ref) async =>
                throw const ApiException(kind: ApiErrorKind.notFound),
          ),
        ],
        child: MaterialApp(
          theme: AppTheme.light,
          locale: const Locale('ru'),
          localizationsDelegates: AppLocales.delegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const PayslipScreen(recordId: 1),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text(l10n.retry), findsOneWidget);
    expect(find.byTooltip(l10n.actionBack), findsOneWidget);
  });
}
