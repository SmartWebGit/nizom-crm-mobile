import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/auth/auth_controller.dart';
import 'package:nizom_crm_mobile/core/center/selected_center_provider.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/network/dio_client.dart';
import 'package:nizom_crm_mobile/core/permissions/role.dart';
import 'package:nizom_crm_mobile/core/subscription/subscription_provider.dart';
import 'package:nizom_crm_mobile/core/theme/app_theme.dart';
import 'package:nizom_crm_mobile/core/utils/format.dart';
import 'package:nizom_crm_mobile/core/utils/provider_retry.dart';
import 'package:nizom_crm_mobile/l10n/app_localizations_ru.dart';

import '../../../support/fake_http_adapter.dart';

/// A person of the month as `GET /Payroll/month-close` sends them; a teacher unless [employeeId].
Map<String, Object?> closeRowJson({
  int mentorId = 1,
  int? recordId,
  int? status,
  int level = 0,
  int action = 3,
  num net = 0,
  String name = 'Каримова Нигора',
  int? employeeId,
  List<Map<String, Object?>> issues = const [],
}) => {
  'recordId': recordId,
  'mentorId': employeeId == null ? mentorId : null,
  'employeeUserId': employeeId,
  'fullName': name,
  'status': status,
  'level': level,
  'nextAction': action,
  'grossAmount': net,
  'netAmount': net,
  'issues': issues,
};

/// The month with [rows]; one teacher with lessons has no contract.
Map<String, Object?> monthCloseJson(
  List<Map<String, Object?>> rows, {
  bool isClosed = false,
}) => {
  'isClosed': isClosed,
  'totals': {
    'staffCount': rows.length,
    'notCalculatedCount': 1,
    'calculatedCount': 1,
    'approvedCount': 1,
    'paidCount': 0,
    'calculatedNetAmount': 3400,
    'approvedNetAmount': 3000,
    'paidNetAmount': 0,
    'totalNetAmount': 6400,
  },
  'rows': rows,
  'mentorsWithoutContract': [
    {
      'mentorId': 9,
      'fullName': 'Саидов Бехруз',
      'lessonCount': 2,
      'heldLessonCount': 1,
      'firstDate': '2026-08-04T00:00:00',
      'lastDate': '2026-08-18T00:00:00',
      'groups': [
        {'groupId': 3, 'groupName': 'IELTS-2', 'lessonCount': 2},
      ],
    },
  ],
};

/// A counted line of a record; [extra] adds the fields of a correction.
Map<String, Object?> lineJson({
  int kind = 0,
  String? key = 'fixed:7',
  num amount = 3000,
  Map<String, Object?> extra = const {},
}) => {
  'kind': kind,
  'key': key,
  'rate': 3000,
  'quantity': 31,
  'base': 31,
  'periodFrom': '2026-08-01T00:00:00',
  'periodTo': '2026-08-31T00:00:00',
  'amount': amount,
  'calculatedAmount': 3000,
  ...extra,
};

/// August 2026 of a teacher as `GET /Payroll/records/{id}` sends it: the salary and a bonus. With
/// [lines], [adjustments] and the rest as given.
Map<String, Object?> recordJson({
  int status = 1,
  num net = 3400,
  bool stale = false,
  bool employee = false,
  List<Map<String, Object?>>? lines,
  List<Map<String, Object?>>? adjustments,
  Map<String, Object?> extra = const {},
}) => {
  'id': 41,
  'mentorId': employee ? null : 1,
  'employeeUserId': employee ? 5 : null,
  'fullName': 'Каримова Нигора',
  'month': 8,
  'year': 2026,
  'status': status,
  'isStale': stale,
  'fixedAmount': 3000,
  'bonusAmount': 400,
  'grossAmount': 3400,
  'netAmount': net,
  'lines':
      lines ??
      [
        lineJson(),
        {'kind': 77, 'amount': 1},
      ],
  'adjustments':
      adjustments ??
      [
        {
          'id': 5,
          'type': 0,
          'amount': 400,
          'reason': 'Лучший месяц',
          'canEdit': true,
          'canDelete': true,
        },
      ],
  'events': [
    {'kind': 0, 'userName': 'Менеджер Карим'},
  ],
  ...extra,
};

/// How the server refuses a change: the HTTP status, its code and its words.
typedef Refusal = ({int status, String code, String? message});

/// The proxy answers for a server that did not: nobody knows whether the change went through.
const Refusal lostAnswer = (status: 502, code: '', message: null);

/// The answers of a fake server: [get] by the path (`null` = an empty `data`), and [write] for
/// everything that changes something ([write] may answer a [Refusal]).
FakeHttpAdapter salaryServer({
  Map<String, Object?> get = const {},
  FutureOr<Object?> Function(String method, String path)? write,
}) => FakeHttpAdapter((options) async {
  if (options.method == 'GET') {
    return jsonBody({'statusCode': 200, 'data': get[options.path]});
  }
  final answer = await write?.call(options.method, options.path);
  return answer is Refusal
      ? jsonBody({
          'code': answer.code,
          'message': answer.message,
        }, statusCode: answer.status)
      : jsonBody({'statusCode': 200, 'data': answer});
});

/// Pumps [child] as the home of an app that can open other screens: a pushed location is shown as
/// its own text ("opened /mentors/1").
Future<void> pumpSalary(
  WidgetTester tester,
  Widget child,
  FakeHttpAdapter server, {
  Role role = Role.manager,
  bool readOnly = false,
  int? centerId = 3,
}) async {
  final router = GoRouter(
    routes: [
      GoRoute(
        path: '/',
        builder: (_, _) => Scaffold(body: child),
      ),
      GoRoute(
        path: '/:rest(.*)',
        builder: (_, state) => Scaffold(body: Text('opened ${state.uri}')),
      ),
    ],
  );
  addTearDown(router.dispose);
  await tester.binding.setSurfaceSize(const Size(400, 2600));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await tester.pumpWidget(
    ProviderScope(
      retry: noProviderRetry,
      overrides: [
        dioProvider.overrideWithValue(fakeDio(server)),
        isReadOnlyProvider.overrideWithValue(readOnly),
        currentRoleProvider.overrideWithValue(role),
        effectiveCenterIdProvider.overrideWithValue(centerId),
      ],
      child: MaterialApp.router(
        theme: AppTheme.light,
        locale: AppLocales.ru,
        supportedLocales: AppLocales.supported,
        localizationsDelegates: AppLocales.delegates,
        routerConfig: router,
      ),
    ),
  );
  await tester.pumpAndSettle();
}

/// The key of the payout form: the sum and how it is paid (cash until another way is picked).
String payoutKey(num amount) {
  final l10n = AppLocalizationsRu();
  return '${l10n.salaryPaySubmit(formatTjs(amount))} · '
      '${l10n.paymentMethodCash}';
}
