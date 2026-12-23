import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/auth/auth_controller.dart';
import 'package:nizom_crm_mobile/core/enums/group_status.dart';
import 'package:nizom_crm_mobile/core/network/dio_client.dart';
import 'package:nizom_crm_mobile/core/permissions/role.dart';
import 'package:nizom_crm_mobile/core/subscription/subscription_provider.dart';
import 'package:nizom_crm_mobile/features/groups/data/groups_repository.dart';
import 'package:nizom_crm_mobile/features/groups/domain/group.dart';
import 'package:nizom_crm_mobile/features/groups/domain/group_form.dart';
import 'package:nizom_crm_mobile/features/groups/presentation/widgets/group_activate_sheet.dart';
import 'package:nizom_crm_mobile/features/groups/presentation/widgets/group_billing_start_sheet.dart';
import 'package:nizom_crm_mobile/features/groups/presentation/widgets/group_more_button.dart';
import 'package:nizom_crm_mobile/features/groups/presentation/widgets/group_term_sheet.dart';
import 'package:nizom_crm_mobile/l10n/app_localizations_ru.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';

import '../../support/fake_http_adapter.dart';
import '../../support/test_app.dart';

final _l10n = AppLocalizationsRu();

Group _group({
  GroupStatus status = GroupStatus.active,
  bool started = true,
  int? durationMonth,
}) => Group(
  id: 7,
  name: 'English A1',
  mentor: GroupMentor.none,
  lessonDays: const {},
  lessonStartTime: '09:00',
  lessonEndTime: '10:30',
  currentWeek: 0,
  totalWeeks: 0,
  currentStudentsCount: 3,
  isCluster: false,
  status: status,
  started: started,
  startDate: DateTime(2026, 12),
  endDate: DateTime(2027, 3),
  durationMonth: durationMonth,
);

/// Opens a sheet from a button with the server answering [answer] to everything.
Future<FakeHttpAdapter> _open(
  WidgetTester tester,
  Future<void> Function(BuildContext context) show, {
  required Object? Function(RequestOptions request) answer,
  Role role = Role.manager,
}) async {
  final adapter = FakeHttpAdapter((request) async {
    final body = answer(request);
    return body is ResponseBody ? body : jsonBody(body);
  });
  await tester.binding.setSurfaceSize(const Size(400, 1200));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await pumpApp(
    tester,
    Builder(
      builder: (context) =>
          TextButton(onPressed: () => show(context), child: const Text('open')),
    ),
    overrides: [
      dioProvider.overrideWithValue(fakeDio(adapter)),
      isReadOnlyProvider.overrideWithValue(false),
      currentRoleProvider.overrideWithValue(role),
    ],
  );
  await tester.tap(find.text('open'));
  await tester.pumpAndSettle();
  return adapter;
}

Future<void> _press(WidgetTester tester, String label) async {
  final button = find.widgetWithText(AppButton, label);
  await tester.ensureVisible(button);
  await tester.tap(button);
  await tester.pumpAndSettle();
}

void main() {
  group('groupLifeActions', () {
    test('a group not started yet is started', () {
      expect(groupLifeActions(Role.manager, _group(started: false)), [
        GroupLifeAction.activate,
        GroupLifeAction.billingStart,
        GroupLifeAction.mentors,
        GroupLifeAction.delete,
      ]);
    });

    test(
      'a running group is extended or finished; the admin has no billing start',
      () {
        expect(groupLifeActions(Role.admin, _group()), [
          GroupLifeAction.extend,
          GroupLifeAction.complete,
          GroupLifeAction.mentors,
          GroupLifeAction.delete,
        ]);
      },
    );

    test('a finished group is brought back', () {
      expect(
        groupLifeActions(Role.manager, _group(status: GroupStatus.completed)),
        [
          GroupLifeAction.reactivate,
          GroupLifeAction.mentors,
          GroupLifeAction.delete,
        ],
      );
    });

    test('the picture is offered when the group can be sent back whole', () {
      final full = _group().copyWith(
        courseId: 9,
        mentor: const GroupMentor(id: 17, fullName: 'Рустам Назаров'),
      );
      expect(
        groupLifeActions(Role.admin, full),
        contains(GroupLifeAction.image),
      );
      final form = GroupForm.of(full)!;
      expect(
        form.toFields(confirmConflicts: true),
        containsPair('CourseId', '9'),
      );
      expect(
        form.toFields(confirmConflicts: true),
        containsPair('LessonStartTime', '09:00'),
      );
    });

    test('a mentor gets nothing', () {
      expect(groupLifeActions(Role.mentor, _group()), isEmpty);
    });
  });

  testWidgets('starting asks how the first period is paid, then sends it', (
    tester,
  ) async {
    final adapter = await _open(
      tester,
      (context) => GroupActivateSheet.show(context, _group(started: false)),
      answer: (request) => request.method == 'GET'
          ? {
              'data': {
                'choiceRequired': true,
                'studentCount': 3,
                'billingStartDate': '2026-12-01',
                'activationDate': '2026-12-10',
                'fullPrice': 300,
                'lessonsPeriodStart': '2026-12-10',
                'lessonsPeriodEnd': '2026-12-31',
                'lessonsLeft': 6,
                'lessonsTotal': 12,
                'lessonsAmount': 150,
              },
            }
          : {'statusCode': 200},
    );

    expect(find.text(_l10n.groupActivateMessage(3)), findsOneWidget);
    await _press(tester, _l10n.groupActivateSubmit);
    expect(find.text(_l10n.groupFirstPeriodMissing), findsOneWidget);
    expect(adapter.requests.where((r) => r.method == 'POST'), isEmpty);

    await tester.tap(find.text(_l10n.groupFirstPeriodFull));
    await tester.pumpAndSettle();
    await _press(tester, _l10n.groupActivateSubmit);

    final post = adapter.requests.last;
    expect(post.method, 'POST');
    expect(post.path, '/GroupActivation/activate/7');
    expect(post.queryParameters, {'firstPeriod': 'Full'});
    expect(find.text(_l10n.groupActivated), findsOneWidget);
  });

  testWidgets('a group whose month was not taken says the night job takes it', (
    tester,
  ) async {
    await _open(
      tester,
      (context) => GroupActivateSheet.show(context, _group(started: false)),
      answer: (request) => request.method == 'GET'
          ? {
              'data': {'choiceRequired': false, 'studentCount': 2},
            }
          : {'code': 'ACTIVATION_CHARGE_FAILED'},
    );

    await _press(tester, _l10n.groupActivateSubmit);
    expect(find.text(_l10n.groupActivatedChargeLater), findsOneWidget);
  });

  testWidgets('extending sends the months', (tester) async {
    final adapter = await _open(
      tester,
      (context) =>
          GroupTermSheet.show(context, _group(), GroupTermAction.extend),
      answer: (_) => {'statusCode': 200},
    );

    await tester.tap(find.byIcon(LucideIcons.plus));
    await tester.pumpAndSettle();
    await _press(tester, _l10n.groupExtendSubmit);

    final post = adapter.requests.single;
    expect(post.path, '/GroupActivation/extend/7');
    expect(post.queryParameters, {'months': 2});
    expect(find.text(_l10n.groupExtended), findsOneWidget);
  });

  testWidgets('bringing back sends no months unless the term is extended', (
    tester,
  ) async {
    final adapter = await _open(
      tester,
      (context) => GroupTermSheet.show(
        context,
        _group(status: GroupStatus.completed),
        GroupTermAction.reactivate,
      ),
      answer: (_) => {'statusCode': 200},
    );

    expect(find.byIcon(LucideIcons.plus), findsNothing);
    await _press(tester, _l10n.groupReactivateSubmit);

    final post = adapter.requests.single;
    expect(post.path, '/GroupActivation/reactivate/7');
    expect(post.queryParameters, isEmpty);
  });

  testWidgets('the payment start date goes without the term when it is kept', (
    tester,
  ) async {
    final adapter = await _open(
      tester,
      (context) =>
          GroupBillingStartSheet.show(context, _group(durationMonth: 3)),
      answer: (_) => {'statusCode': 200},
    );

    expect(find.text(_l10n.groupBillingStartJournalActive), findsOneWidget);
    await _press(tester, _l10n.studentSaveSubmit);
    // The running group's month is charged at once: it asks first.
    expect(adapter.requests, isEmpty);
    expect(find.text(_l10n.groupBillingStartConfirmTitle), findsOneWidget);
    await _press(tester, _l10n.groupBillingStartConfirmSubmit);

    final put = adapter.requests.single;
    expect(put.method, 'PUT');
    expect(put.path, '/GroupActivation/billing-start/7');
    expect(put.data, {'billingStartDate': '2026-12-01'});
    expect(find.text(_l10n.groupBillingStartSaved), findsOneWidget);
  });

  testWidgets('a group not started yet saves the date without a question', (
    tester,
  ) async {
    final adapter = await _open(
      tester,
      (context) => GroupBillingStartSheet.show(
        context,
        _group(started: false, durationMonth: 3),
      ),
      answer: (_) => {'statusCode': 200},
    );

    expect(find.text(_l10n.groupBillingStartJournalNotStarted), findsOneWidget);
    await _press(tester, _l10n.studentSaveSubmit);
    expect(adapter.requests.single.path, '/GroupActivation/billing-start/7');
  });

  testWidgets('a changed term goes with the payment start date', (
    tester,
  ) async {
    final adapter = await _open(
      tester,
      (context) =>
          GroupBillingStartSheet.show(context, _group(durationMonth: 3)),
      answer: (_) => {'statusCode': 200},
    );

    await tester.tap(find.byIcon(LucideIcons.plus));
    await tester.pumpAndSettle();
    await _press(tester, _l10n.studentSaveSubmit);
    await _press(tester, _l10n.groupBillingStartConfirmSubmit);

    expect(adapter.requests.single.data, {
      'billingStartDate': '2026-12-01',
      'months': 4,
    });
  });

  testWidgets('finishing asks first and then sends', (tester) async {
    final adapter = FakeHttpAdapter((_) async => jsonBody({'statusCode': 200}));
    await pumpApp(
      tester,
      GroupMoreButton(group: _group()),
      overrides: [
        dioProvider.overrideWithValue(fakeDio(adapter)),
        isReadOnlyProvider.overrideWithValue(false),
        currentRoleProvider.overrideWithValue(Role.admin),
      ],
    );

    await tester.tap(find.byTooltip(_l10n.groupMoreActions));
    await tester.pumpAndSettle();
    expect(find.text(_l10n.groupBillingStartAction), findsNothing);
    expect(find.text(_l10n.groupActivateAction), findsNothing);
    await tester.tap(find.text(_l10n.groupCompleteAction));
    await tester.pumpAndSettle();
    expect(find.text(_l10n.groupCompleteConfirm), findsOneWidget);
    expect(adapter.requests, isEmpty);

    await tester.tap(find.text(_l10n.groupCompleteAction).last);
    await tester.pumpAndSettle();
    expect(adapter.requests.single.path, '/GroupActivation/complete/7');
    expect(find.text(_l10n.groupCompleted), findsOneWidget);
  });

  testWidgets('a paused subscription says why instead of the menu', (
    tester,
  ) async {
    await pumpApp(
      tester,
      GroupMoreButton(group: _group()),
      overrides: [
        isReadOnlyProvider.overrideWithValue(true),
        currentRoleProvider.overrideWithValue(Role.admin),
      ],
    );

    await tester.tap(find.byTooltip(_l10n.groupMoreActions));
    await tester.pumpAndSettle();
    expect(find.text(_l10n.groupCompleteAction), findsNothing);
    expect(find.text(_l10n.subscriptionReadOnlyBanner), findsOneWidget);
  });

  testWidgets('a stale preview asks again and the new choice is sent', (
    tester,
  ) async {
    var previews = 0;
    var posts = 0;
    final adapter = await _open(
      tester,
      (context) => GroupActivateSheet.show(context, _group(started: false)),
      answer: (request) {
        if (request.method == 'GET') {
          previews++;
          return {
            'data': {
              'choiceRequired': true,
              'studentCount': 3,
              'billingStartDate': '2026-12-01',
              'fullPrice': 300,
              'lessonsPeriodStart': '2026-12-10',
              'lessonsPeriodEnd': '2026-12-31',
              'lessonsLeft': 6,
              'lessonsTotal': 12,
              'lessonsAmount': 150,
            },
          };
        }
        posts++;
        return posts == 1
            ? jsonBody({
                'code': 'ACTIVATION_FIRST_PERIOD_REQUIRED',
                'message': 'Дата начала оплаты изменилась',
              }, statusCode: 400)
            : {'statusCode': 200};
      },
    );

    await tester.tap(find.text(_l10n.groupFirstPeriodFull));
    await tester.pumpAndSettle();
    await _press(tester, _l10n.groupActivateSubmit);
    expect(previews, 2);
    expect(find.text('Дата начала оплаты изменилась'), findsOneWidget);

    await tester.tap(find.text(_l10n.groupFirstPeriodLessons));
    await tester.pumpAndSettle();
    await _press(tester, _l10n.groupActivateSubmit);
    final post = adapter.requests.lastWhere((r) => r.method == 'POST');
    expect(post.queryParameters, {'firstPeriod': 'Lessons'});
    expect(find.text(_l10n.groupActivated), findsOneWidget);
  });

  testWidgets('a group past its end is brought back with new months', (
    tester,
  ) async {
    final adapter = await _open(
      tester,
      (context) => GroupTermSheet.show(
        context,
        _group(status: GroupStatus.completed).copyWith(endDate: DateTime(2020)),
        GroupTermAction.reactivate,
      ),
      answer: (_) => {'statusCode': 200},
    );

    expect(find.byIcon(LucideIcons.plus), findsOneWidget);
    await tester.tap(find.byIcon(LucideIcons.plus));
    await tester.pumpAndSettle();
    await _press(tester, _l10n.groupReactivateSubmit);
    expect(adapter.requests.single.queryParameters, {'months': 2});
  });

  testWidgets('deleting asks first, then leaves the group screen', (
    tester,
  ) async {
    final adapter = FakeHttpAdapter((_) async => jsonBody({'statusCode': 200}));
    await pumpApp(
      tester,
      GroupMoreButton(group: _group(started: false)),
      overrides: [
        dioProvider.overrideWithValue(fakeDio(adapter)),
        isReadOnlyProvider.overrideWithValue(false),
        currentRoleProvider.overrideWithValue(Role.manager),
      ],
    );

    await tester.tap(find.byTooltip(_l10n.groupMoreActions));
    await tester.pumpAndSettle();
    await tester.tap(find.text(_l10n.groupDeleteAction));
    await tester.pumpAndSettle();
    expect(find.text(_l10n.groupDeleteMessage('English A1')), findsOneWidget);
    await tester.tap(find.text(_l10n.groupDeleteAction).last);
    await tester.pumpAndSettle();

    final delete = adapter.requests.single;
    expect(delete.method, 'DELETE');
    expect(delete.path, '/Group/7');
    expect(find.text(_l10n.groupDeleted), findsOneWidget);
  });

  test('a new picture goes with the group as it is', () async {
    final adapter = FakeHttpAdapter((_) async => jsonBody({'statusCode': 200}));
    final form = GroupForm.of(
      _group().copyWith(
        courseId: 9,
        mentor: const GroupMentor(id: 17, fullName: 'Рустам Назаров'),
      ),
    )!;
    await GroupsRepository(fakeDio(adapter))
        .updateImage(7, form, [1, 2, 3], 'group.jpg');

    final request = adapter.requests.single;
    expect(request.method, 'PUT');
    expect(request.path, '/Group/7');
    final data = request.data as FormData;
    expect(Map.fromEntries(data.fields), containsPair('MentorId', '17'));
    expect(data.files.single.key, 'Image');
    expect(data.files.single.value.filename, 'group.jpg');
  });
}
