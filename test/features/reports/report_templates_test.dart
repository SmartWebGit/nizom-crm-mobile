import 'package:flutter_test/flutter_test.dart';
import 'package:nizom_crm_mobile/core/permissions/role.dart';
import 'package:nizom_crm_mobile/features/reports/domain/report_catalog.dart';
import 'package:nizom_crm_mobile/features/reports/domain/report_period_preset.dart';
import 'package:nizom_crm_mobile/features/reports/domain/report_query.dart';
import 'package:nizom_crm_mobile/features/reports/presentation/screens/report_screen.dart';
import 'package:nizom_crm_mobile/features/reports/presentation/widgets/report_template_tile.dart';
import 'package:nizom_crm_mobile/l10n/app_localizations_ru.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_text_field.dart';

import '../../support/fake_http_adapter.dart';
import 'support/pump_reports.dart';

final _l10n = AppLocalizationsRu();

const _shared = 'Наличные за прошлый месяц';
const _own = 'По дням';

/// The screen opened with a filter that is not in any template.
const _screen = ReportScreen(
  link: ReportLink(
    'payments',
    ReportQuery(
      filters: {
        'method': ['card'],
      },
    ),
  ),
);

Finder _tile(String name) => find.widgetWithText(ReportTemplateTile, name);

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<FakeHttpAdapter> _openList(
  WidgetTester tester, {
  Role role = Role.manager,
  bool readOnly = false,
  FakeHttpAdapter? server,
}) async {
  final (server: adapter, opened: _) = await pumpReports(
    tester,
    _screen,
    role: role,
    readOnly: readOnly,
    server: server,
  );
  await _tap(tester, find.byTooltip(_l10n.reportsTemplates));
  return adapter;
}

/// The last request that was not a read.
({String call, Object? body}) _lastWrite(FakeHttpAdapter server) {
  final request = server.requests.lastWhere(
    (r) => r.path.startsWith('/Reports/templates') && r.method != 'GET',
  );
  return (call: '${request.method} ${request.path}', body: request.data);
}

void main() {
  testWidgets('a tap asks the report with the template', (tester) async {
    final server = await _openList(tester);
    expect(
      find.text(
        '${_l10n.reportsTemplateShared} · ${_l10n.periodLastMonth} · '
        'Сафаров Далер',
      ),
      findsOneWidget,
    );

    await _tap(tester, _tile(_shared));
    final run = lastRun(server);
    expect(run['filters'], {
      'method': ['cash'],
    });
    expect(run['columns'], ['student', 'paidAt']);
    expect(run['sort'], {'key': 'amount', 'direction': 'desc'});
    expect(
      run['period'],
      ReportPeriodPreset.lastMonth
          .applyTo(const ReportQuery(), ReportPeriodType.range)
          .toRequest()['period'],
    );

    // Opened again, the list says which one is on.
    await _tap(tester, find.byTooltip(_l10n.reportsTemplates));
    expect(tester.widget<ReportTemplateTile>(_tile(_shared)).selected, isTrue);
    expect(tester.widget<ReportTemplateTile>(_tile(_own)).selected, isFalse);
  });

  testWidgets('only the ones the person may change have the menu', (
    tester,
  ) async {
    await _openList(tester);
    expect(tester.widget<ReportTemplateTile>(_tile(_shared)).onMore, isNull);
    expect(tester.widget<ReportTemplateTile>(_tile(_own)).onMore, isNotNull);
  });

  testWidgets('a paused subscription lets apply but not change', (
    tester,
  ) async {
    final server = await _openList(tester, readOnly: true);
    expect(tester.widget<ReportTemplateTile>(_tile(_own)).onMore, isNull);
    expect(
      tester
          .widget<AppButton>(
            find.widgetWithText(AppButton, _l10n.reportsTemplateNew),
          )
          .locked,
      isTrue,
    );
    await _tap(tester, _tile(_own));
    expect(lastRun(server)['groupBy'], 'byDay');
  });

  testWidgets('a new one takes what is on screen, a name is a must', (
    tester,
  ) async {
    final server = await _openList(tester);
    await _tap(
      tester,
      find.widgetWithText(AppButton, _l10n.reportsTemplateNew),
    );
    final save = find.widgetWithText(AppButton, _l10n.studentSaveSubmit);
    await _tap(tester, save);
    expect(find.text(_l10n.reportsTemplateNameRequired), findsOneWidget);

    await tester.enterText(find.byType(AppTextField), 'По карте');
    await _tap(tester, find.text(_l10n.reportsTemplateShare));
    await _tap(tester, save);
    final (:call, :body) = _lastWrite(server);
    expect(call, 'POST /Reports/templates');
    expect(body, {
      'centerId': null,
      'reportKey': 'payments',
      'name': 'По карте',
      'isShared': true,
      'periodPreset': 'thisMonth',
      'settings': {
        'filters': {
          'method': ['card'],
        },
        'columns': <String>[],
        'groupBy': null,
        'sort': null,
      },
    });
    expect(find.text(_l10n.reportsTemplateSaved), findsOneWidget);
    await tester.pump(const Duration(seconds: 10));
    await tester.pumpAndSettle();
  });

  testWidgets('an Admin cannot share', (tester) async {
    await _openList(tester, role: Role.admin);
    await _tap(
      tester,
      find.widgetWithText(AppButton, _l10n.reportsTemplateNew),
    );
    expect(find.text(_l10n.reportsTemplateShare), findsNothing);
  });

  group('changing', () {
    Future<FakeHttpAdapter> openForm(WidgetTester tester) async {
      final server = await _openList(tester);
      await _tap(tester, find.byTooltip(_l10n.groupMoreActions));
      await _tap(tester, find.text(_l10n.reportsTemplateEdit));
      await tester.enterText(find.byType(AppTextField), 'Каждый день');
      return server;
    }

    Map<String, Object?> settings(FakeHttpAdapter server) =>
        (_lastWrite(server).body! as Map)['settings'] as Map<String, Object?>;

    testWidgets('a new name leaves what the template remembers', (
      tester,
    ) async {
      final server = await openForm(tester);
      await _tap(
        tester,
        find.widgetWithText(AppButton, _l10n.studentSaveSubmit),
      );
      final (:call, :body) = _lastWrite(server);
      expect(call, 'PUT /Reports/templates/2');
      expect((body! as Map)['name'], 'Каждый день');
      expect((body as Map)['periodPreset'], isNull);
      expect(settings(server)['groupBy'], 'byDay');
      expect(settings(server)['filters'], isEmpty);
      await tester.pump(const Duration(seconds: 10));
      await tester.pumpAndSettle();
    });

    testWidgets('the switch takes what is on screen instead', (tester) async {
      final server = await openForm(tester);
      await _tap(tester, find.text(_l10n.reportsTemplateFromScreen));
      await _tap(
        tester,
        find.widgetWithText(AppButton, _l10n.studentSaveSubmit),
      );
      expect(settings(server)['groupBy'], isNull);
      expect(settings(server)['filters'], {
        'method': ['card'],
      });
      await tester.pump(const Duration(seconds: 10));
      await tester.pumpAndSettle();
    });
  });

  testWidgets('deleting asks first, a refusal says why', (tester) async {
    final server = await _openList(
      tester,
      server: reportsServer(
        refuse: (request) =>
            request.method == 'DELETE' ? 'Шаблон уже удалён' : null,
      ),
    );
    await _tap(tester, find.byTooltip(_l10n.groupMoreActions));
    await _tap(tester, find.text(_l10n.reportsTemplateDelete));
    expect(find.text(_l10n.reportsTemplateDeleteAsk(_own)), findsOneWidget);
    expect(server.requests.where((r) => r.method == 'DELETE'), isEmpty);

    await tester.tap(
      find.widgetWithText(AppButton, _l10n.reportsTemplateDelete),
    );
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));
    expect(server.requests.last.path, '/Reports/templates/2');
    expect(find.text('Шаблон уже удалён'), findsOneWidget);
    await tester.pump(const Duration(seconds: 10));
    await tester.pumpAndSettle();
  });
}
