import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/auth/auth_controller.dart';
import 'package:nizom_crm_mobile/core/center/selected_center_provider.dart';
import 'package:nizom_crm_mobile/core/network/dio_client.dart';
import 'package:nizom_crm_mobile/core/network/idempotency.dart';
import 'package:nizom_crm_mobile/core/permissions/role.dart';
import 'package:nizom_crm_mobile/core/subscription/subscription_provider.dart';
import 'package:nizom_crm_mobile/features/groups/presentation/widgets/student_group_sheet.dart';
import 'package:nizom_crm_mobile/l10n/app_localizations_ru.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_switch.dart';

import '../../support/fake_http_adapter.dart';
import '../../support/test_app.dart';

final _l10n = AppLocalizationsRu();

Map<String, Object?> _groups() => {
  'pageNumber': 1,
  'pageSize': 200,
  'totalPages': 1,
  'totalRecords': 4,
  'data': [
    {
      'id': 41,
      'name': 'English A1',
      'status': 0,
      'course': {'id': 1},
      'center': {'id': 3},
    },
    {
      'id': 42,
      'name': 'English A1 evening',
      'status': 1,
      'course': {'id': 1},
      'center': {'id': 3},
    },
    {
      'id': 43,
      'name': 'English A2',
      'status': 0,
      'course': {'id': 2},
      'center': {'id': 3},
    },
    {
      'id': 44,
      'name': 'English A0',
      'status': 2,
      'course': {'id': 1},
      'center': {'id': 3},
    },
    {
      'id': 45,
      'name': 'Other branch',
      'status': 0,
      'course': {'id': 1},
      'center': {'id': 9},
    },
  ],
};

Map<String, Object?> _student({
  String fingerprint = 'f1',
  num? fullAmount,
  num? lessonsAmount,
}) => {
  'studentId': 501,
  'studentName': 'Фотима Каримова',
  'canTransfer': true,
  'warnings': ['DIFFERENT_COURSE', 'SOMETHING_NEW'],
  'fingerprint': fingerprint,
  'source': {
    'lessonsPassed': 4,
    'lessonsTotal': 13,
    'keptAmount': 31,
    'debtAmount': 0,
    'movedAmount': 69,
    'waivableAmount': 31,
  },
  'target': {
    'lessonsLeft': 9,
    'lessonsTotal': 13,
    'amount': 104,
    'maxManualAmount': 150,
    'maxAffordableManualAmount': 120,
    'fullAmount': fullAmount,
    'lessonsAmount': lessonsAmount,
  },
  'wallet': {'balanceAfter': -35, 'shortfall': 35},
};

Map<String, Object?> _preview(Map<String, Object?> student) => {
  'data': {
    'students': [student],
  },
};

const _moved = {
  'data': {
    'movedCount': 1,
    'students': [
      {'targetShortfall': 0},
    ],
  },
};

/// Moving a student between course groups: the preview shows the money, "Move" confirms it.
void main() {
  Future<FakeHttpAdapter> open(
    WidgetTester tester, {
    required Object? Function(RequestOptions request) answer,
    Role role = Role.manager,
  }) async {
    final adapter = FakeHttpAdapter((request) async {
      if (request.path == '/Group/paginated') return jsonBody(_groups());
      if (request.method == 'GET') return jsonBody({'data': <Object>[]});
      final body = answer(request);
      return body is ResponseBody ? body : jsonBody(body);
    });
    await tester.binding.setSurfaceSize(const Size(400, 1800));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await pumpApp(
      tester,
      Builder(
        builder: (context) => TextButton(
          onPressed: () => StudentGroupSheet.transfer(
            context,
            groupId: 41,
            studentId: 501,
            studentName: 'Фотима Каримова',
          ),
          child: const Text('open'),
        ),
      ),
      overrides: [
        dioProvider.overrideWithValue(fakeDio(adapter)),
        isReadOnlyProvider.overrideWithValue(false),
        currentRoleProvider.overrideWithValue(role),
        centerIdFilterProvider.overrideWithValue(null),
      ],
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    return adapter;
  }

  Future<void> pick(WidgetTester tester, String group) async {
    await tester.tap(find.text(_l10n.groupFormPick));
    await tester.pumpAndSettle();
    await tester.tap(find.text(group));
    await tester.pumpAndSettle();
  }

  Finder submit() => find.widgetWithText(AppButton, _l10n.groupTransferSubmit);

  Future<void> move(WidgetTester tester) async {
    await tester.ensureVisible(submit());
    await tester.tap(submit());
    await tester.pumpAndSettle();
  }

  List<RequestOptions> posts(FakeHttpAdapter adapter, String end) => [
    for (final request in adapter.requests)
      if (request.method == 'POST' && request.path.endsWith(end)) request,
  ];

  testWidgets('the preview shows the money; "Move" confirms it with the '
      'fingerprint and a key', (tester) async {
    final adapter = await open(
      tester,
      answer: (request) =>
          request.path.endsWith('/preview') ? _preview(_student()) : _moved,
    );
    expect(find.text(_l10n.transferPickTarget), findsOneWidget);
    await pick(tester, 'English A1 evening');

    expect(find.text(_l10n.transferMoved), findsOneWidget);
    expect(find.text('69\u00A0TJS'), findsOneWidget);
    expect(find.text(_l10n.transferShortfall('35\u00A0TJS')), findsOneWidget);
    expect(find.text(_l10n.transferWarnOtherCourse), findsOneWidget);
    // A code the app does not know is not shown.
    expect(find.textContaining('SOMETHING_NEW'), findsNothing);
    await move(tester);

    expect(posts(adapter, '/preview').single.data, {
      'sourceGroupId': 41,
      'targetGroupId': 42,
      'studentIds': [501],
    });
    final confirm = posts(adapter, '/StudentGroup/transfer/confirm').single;
    expect(confirm.headers[idempotencyHeader], isNotEmpty);
    expect(confirm.data, {
      'sourceGroupId': 41,
      'targetGroupId': 42,
      'items': [
        {'studentId': 501, 'fingerprint': 'f1', 'waiveAttendedLessons': false},
      ],
    });
    expect(find.text(_l10n.transferDone(1)), findsOneWidget);
  });

  testWidgets('a stale preview is read again and confirmed with a new key', (
    tester,
  ) async {
    var previews = 0;
    var confirms = 0;
    final adapter = await open(
      tester,
      answer: (request) {
        if (request.path.endsWith('/preview')) {
          return _preview(_student(fingerprint: 'f${++previews}'));
        }
        if (++confirms == 1) {
          return jsonBody({'code': 'TRANSFER_PREVIEW_STALE'}, statusCode: 409);
        }
        return _moved;
      },
    );
    await pick(tester, 'English A1 evening');
    await move(tester);
    expect(find.text(_l10n.transferStale), findsOneWidget);
    await move(tester);

    final sent = posts(adapter, '/confirm');
    expect(sent, hasLength(2));
    expect(
      sent.last.headers[idempotencyHeader],
      isNot(sent.first.headers[idempotencyHeader]),
    );
    expect(
      ((sent.last.data as Map)['items'] as List).single,
      containsPair('fingerprint', 'f2'),
    );
  });

  testWidgets('a group started today asks for the first period before it '
      'counts', (tester) async {
    final adapter = await open(
      tester,
      answer: (request) {
        if (request.path.endsWith('/confirm')) return _moved;
        final data = request.data as Map;
        if (data['firstPeriod'] == null) {
          return jsonBody({
            'code': 'JOIN_FIRST_PERIOD_REQUIRED',
          }, statusCode: 400);
        }
        return _preview(_student(fullAmount: 150, lessonsAmount: 104));
      },
    );
    await pick(tester, 'English A1 evening');
    expect(find.text(_l10n.transferFirstPeriodRequired), findsOneWidget);
    expect(tester.widget<AppButton>(submit()).onPressed, isNull);

    await tester.tap(find.text(_l10n.groupFirstPeriodFull));
    await tester.pumpAndSettle();
    expect(
      find.text('${_l10n.groupFirstPeriodFull} · 150\u00A0TJS'),
      findsOneWidget,
    );
    await move(tester);
    expect(
      (posts(adapter, '/confirm').single.data as Map)['firstPeriod'],
      'Full',
    );
  });

  testWidgets("the manager's decision needs a reason and limits the sum", (
    tester,
  ) async {
    final adapter = await open(
      tester,
      answer: (request) =>
          request.path.endsWith('/preview') ? _preview(_student()) : _moved,
    );
    await pick(tester, 'English A1 evening');
    await tester.ensureVisible(find.text(_l10n.transferDecisionTitle));
    await tester.tap(find.text(_l10n.transferDecisionTitle));
    await tester.pumpAndSettle();

    final amount = find.byType(TextFormField).first;
    await tester.enterText(amount, '130');
    await tester.pumpAndSettle(const Duration(seconds: 1));
    expect(
      find.text(_l10n.transferOwnAmountTooLarge('120\u00A0TJS')),
      findsOneWidget,
    );
    expect(tester.widget<AppButton>(submit()).onPressed, isNull);

    await tester.enterText(amount, '100');
    await tester.pumpAndSettle(const Duration(seconds: 1));
    expect(
      posts(adapter, '/preview').last.data,
      contains('targetAmountOverride'),
    );
    expect(tester.widget<AppButton>(submit()).onPressed, isNull);

    final reason = find.byType(TextFormField).last;
    await tester.ensureVisible(reason);
    await tester.enterText(reason, 'наша ошибка');
    await tester.pumpAndSettle();
    await move(tester);

    final item =
        ((posts(adapter, '/confirm').single.data as Map)['items'] as List)
            .single;
    expect(item, containsPair('targetAmountOverride', 100));
    expect(item, containsPair('reason', 'наша ошибка'));
  });

  testWidgets('an admin is offered only the same course and no decision', (
    tester,
  ) async {
    await open(tester, role: Role.admin, answer: (_) => _preview(_student()));
    await tester.tap(find.text(_l10n.groupFormPick));
    await tester.pumpAndSettle();
    expect(find.text('English A1 evening'), findsOneWidget);
    // Another course, and a finished group.
    expect(find.text('English A2'), findsNothing);
    expect(find.text('English A0'), findsNothing);
    expect(find.text('Other branch'), findsNothing);
    await tester.tap(find.text('English A1 evening'));
    await tester.pumpAndSettle();
    expect(find.text(_l10n.transferDecisionTitle), findsNothing);
  });

  testWidgets('a resend after a lost answer carries the same key', (
    tester,
  ) async {
    var confirms = 0;
    final adapter = await open(
      tester,
      answer: (request) {
        if (request.path.endsWith('/preview')) return _preview(_student());
        if (++confirms == 1) return jsonBody({}, statusCode: 500);
        return _moved;
      },
    );
    await pick(tester, 'English A1 evening');
    await move(tester);
    await move(tester);

    final sent = posts(adapter, '/confirm');
    expect(sent, hasLength(2));
    expect(
      sent.last.headers[idempotencyHeader],
      sent.first.headers[idempotencyHeader],
    );
    expect(sent.last.data, sent.first.data);
  });

  testWidgets('a sum above the limit is sent once letting the lessons go '
      'raises it', (tester) async {
    Map<String, Object?> answer(RequestOptions request) {
      final data = request.data as Map;
      final student = _student(fingerprint: '${data['targetAmountOverride']}');
      (student['target']! as Map)['maxAffordableManualAmount'] =
          data['waiveAttendedLessons'] == true ? 150 : 69;
      return _preview(student);
    }

    final adapter = await open(
      tester,
      answer: (request) =>
          request.path.endsWith('/preview') ? answer(request) : _moved,
    );
    await pick(tester, 'English A1 evening');
    await tester.ensureVisible(find.text(_l10n.transferDecisionTitle));
    await tester.tap(find.text(_l10n.transferDecisionTitle));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).first, '90');
    await tester.pumpAndSettle(const Duration(seconds: 1));
    expect(
      find.text(_l10n.transferOwnAmountTooLarge('69\u00A0TJS')),
      findsOneWidget,
    );

    await tester.ensureVisible(find.byType(AppSwitch));
    await tester.tap(find.byType(AppSwitch));
    await tester.pumpAndSettle();
    final reason = find.byType(TextFormField).last;
    await tester.ensureVisible(reason);
    await tester.enterText(reason, 'наша ошибка');
    await tester.pumpAndSettle();
    await move(tester);

    final item =
        ((posts(adapter, '/confirm').single.data as Map)['items'] as List)
                .single
            as Map;
    expect(item['targetAmountOverride'], 90);
    // The fingerprint is the one of the preview counted with this very sum.
    expect(item['fingerprint'], '90');
    expect(item['waiveAttendedLessons'], isTrue);
  });

  testWidgets('a refused sum takes the old sums off the screen', (
    tester,
  ) async {
    await open(
      tester,
      answer: (request) => (request.data as Map)['targetAmountOverride'] == null
          ? _preview(_student())
          : jsonBody({'message': 'На балансе не хватает 30'}, statusCode: 400),
    );
    await pick(tester, 'English A1 evening');
    await tester.ensureVisible(find.text(_l10n.transferDecisionTitle));
    await tester.tap(find.text(_l10n.transferDecisionTitle));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).first, '100');
    await tester.pumpAndSettle(const Duration(seconds: 1));

    expect(find.text('На балансе не хватает 30'), findsOneWidget);
    expect(find.text(_l10n.transferMoved), findsNothing);
    expect(tester.widget<AppButton>(submit()).onPressed, isNull);
  });
}
