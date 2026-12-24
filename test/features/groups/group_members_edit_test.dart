import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/auth/auth_controller.dart';
import 'package:nizom_crm_mobile/core/center/selected_center_provider.dart';
import 'package:nizom_crm_mobile/core/enums/group_status.dart';
import 'package:nizom_crm_mobile/core/network/dio_client.dart';
import 'package:nizom_crm_mobile/core/permissions/role.dart';
import 'package:nizom_crm_mobile/core/sound/app_sound.dart';
import 'package:nizom_crm_mobile/core/subscription/subscription_provider.dart';
import 'package:nizom_crm_mobile/features/groups/domain/group.dart';
import 'package:nizom_crm_mobile/features/groups/domain/group_student.dart';
import 'package:nizom_crm_mobile/features/groups/presentation/providers/group_students_provider.dart';
import 'package:nizom_crm_mobile/features/groups/presentation/widgets/group_add_students_sheet.dart';
import 'package:nizom_crm_mobile/features/groups/presentation/widgets/group_discount_sheet.dart';
import 'package:nizom_crm_mobile/features/groups/presentation/widgets/group_leave_sheet.dart';
import 'package:nizom_crm_mobile/features/groups/presentation/widgets/group_mentors_sheet.dart';
import 'package:nizom_crm_mobile/features/groups/presentation/widgets/group_student_menu.dart';
import 'package:nizom_crm_mobile/features/groups/presentation/widgets/student_group_sheet.dart';
import 'package:nizom_crm_mobile/features/mentors/domain/mentor_option.dart';
import 'package:nizom_crm_mobile/features/mentors/presentation/providers/mentor_options_provider.dart';
import 'package:nizom_crm_mobile/l10n/app_localizations_ru.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';

import '../../support/fake_http_adapter.dart';
import '../../support/record_sounds.dart';
import '../../support/test_app.dart';

final _l10n = AppLocalizationsRu();

const _group = Group(
  id: 41,
  name: 'English A1',
  mentor: GroupMentor(id: 17, fullName: 'Рустам Назаров'),
  lessonDays: {},
  lessonStartTime: '09:00',
  lessonEndTime: '10:30',
  currentWeek: 0,
  totalWeeks: 0,
  currentStudentsCount: 1,
  isCluster: false,
  status: GroupStatus.active,
  started: true,
);

final _student = GroupStudent.fromJson({
  'student': {
    'id': 501,
    'fullName': 'Фотима Каримова',
    'discount': {'id': 87, 'discountAmount': 100.00},
  },
  'isLeft': false,
});

/// A button that runs [show], with the server answering [answer] (or errors with a [ResponseBody]).
Future<FakeHttpAdapter> _open(
  WidgetTester tester,
  Future<void> Function(BuildContext context, WidgetRef ref) show, {
  required Object? Function(RequestOptions request) answer,
  List<Override> overrides = const [],
  bool readOnly = false,
}) async {
  final adapter = FakeHttpAdapter((request) async {
    final body = answer(request);
    return body is ResponseBody ? body : jsonBody(body);
  });
  await tester.binding.setSurfaceSize(const Size(400, 1400));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await pumpApp(
    tester,
    Consumer(
      builder: (context, ref, _) => TextButton(
        onPressed: () => show(context, ref),
        child: const Text('open'),
      ),
    ),
    overrides: [
      dioProvider.overrideWithValue(fakeDio(adapter)),
      isReadOnlyProvider.overrideWithValue(readOnly),
      currentRoleProvider.overrideWithValue(Role.manager),
      centerIdFilterProvider.overrideWithValue(null),
      ...overrides,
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

/// `join-preview`: two sums, the choice mandatory on the activation day.
Map<String, Object?> _preview({bool required = false}) => {
  'periodStart': '2026-12-10',
  'periodEnd': '2027-01-01',
  'amount': required ? 500 : 346,
  'choiceRequired': required,
  'periodStatus': 'New',
  'fullOption': {
    'periodStart': '2026-12-01',
    'periodEnd': '2027-01-01',
    'amount': 500,
  },
  'lessonsOption': {
    'periodStart': '2026-12-10',
    'periodEnd': '2027-01-01',
    'amount': 346,
    'exactAmount': 346.15,
    'lessonsLeft': 9,
    'lessonsTotal': 13,
  },
};

Iterable<RequestOptions> _writes(FakeHttpAdapter adapter) =>
    adapter.requests.where((request) => request.method != 'GET');

void main() {
  test('the discount comes from the student block', () {
    expect(_student.discountId, 87);
    expect(_student.discountAmount, 100);
  });

  testWidgets('adding picks several students, not those already in the group, '
      'and asks how the first period is paid when the server does', (
    tester,
  ) async {
    var asked = false;
    final adapter = await _open(
      tester,
      (context, _) => GroupAddStudentsSheet.show(context, _group),
      overrides: [
        groupStudentsProvider.overrideWith((ref, id) async => [_student]),
      ],
      answer: (request) {
        if (request.path.endsWith('join-preview')) {
          return {'data': _preview(required: asked)};
        }
        if (request.method == 'GET') {
          return {
            'pageNumber': 1,
            'pageSize': 20,
            'totalPages': 1,
            'totalRecords': 3,
            'data': [
              {'id': 501, 'fullName': 'Фотима Каримова', 'groups': []},
              {'id': 502, 'fullName': 'Алиев Али', 'groups': []},
              {'id': 503, 'fullName': 'Саидова Мадина', 'groups': []},
            ],
          };
        }
        if (!asked) {
          asked = true;
          return jsonBody({
            'code': 'JOIN_FIRST_PERIOD_REQUIRED',
            'message': 'Группа активирована сегодня',
          }, statusCode: 400);
        }
        return {'statusCode': 201};
      },
    );

    expect(find.text(_l10n.groupAddStudentsInGroup), findsOneWidget);
    await tester.tap(find.text('Фотима Каримова'));
    await tester.tap(find.text('Алиев Али'));
    await tester.tap(find.text('Саидова Мадина'));
    await tester.pumpAndSettle();
    // Several students: the course price, asked without a student.
    expect(
      adapter.requests
          .lastWhere((r) => r.path.endsWith('join-preview'))
          .queryParameters,
      isEmpty,
    );
    expect(find.text(_l10n.joinNoDiscounts), findsOneWidget);
    await _press(tester, _l10n.groupAddStudentsSubmit(2));

    // Read again: the server now insists, so nothing is sent until the way is chosen.
    expect(find.text('Группа активирована сегодня'), findsOneWidget);
    expect(find.text(_l10n.joinChoiceRequiredSeveral('01.12.2026')), findsOne);
    expect(
      tester
          .widget<AppButton>(
            find.widgetWithText(AppButton, _l10n.groupAddStudentsSubmit(2)),
          )
          .onPressed,
      isNull,
    );
    await tester.tap(find.textContaining(_l10n.groupFirstPeriodLessons));
    await tester.pumpAndSettle();
    await _press(tester, _l10n.groupAddStudentsSubmit(2));

    final post = _writes(adapter).last;
    expect(post.path, '/StudentGroup/group/41/students');
    expect(post.data, [502, 503]);
    expect(post.queryParameters, {'firstPeriod': 'Lessons'});
    expect(find.text(_l10n.groupStudentsAdded), findsOneWidget);
  });

  testWidgets('a student is added to one more group from their card', (
    tester,
  ) async {
    final adapter = await _open(
      tester,
      (context, _) => StudentGroupSheet.add(
        context,
        studentId: 501,
        studentName: 'Фотима Каримова',
      ),
      answer: (request) => request.path == '/Group/paginated'
          ? {
              'pageNumber': 1,
              'pageSize': 200,
              'totalPages': 1,
              'totalRecords': 1,
              'data': [
                {'id': 42, 'name': 'English A2', 'status': 0},
              ],
            }
          : request.path.endsWith('join-preview')
          ? {'data': _preview()}
          : request.method == 'GET'
          ? {'data': <Object>[]}
          : {'statusCode': 201},
    );

    expect(find.text(_l10n.studentAddToGroup), findsOneWidget);
    await tester.tap(find.text(_l10n.groupFormPick));
    await tester.pumpAndSettle();
    await tester.tap(find.text('English A2'));
    await tester.pumpAndSettle();
    // Both sums are shown, "for the lessons left" picked as the server's default.
    expect(find.text(_l10n.joinChoiceOptional), findsOneWidget);
    expect(
      find.text('${_l10n.groupFirstPeriodFull} · 500\u00A0TJS'),
      findsOneWidget,
    );
    expect(find.textContaining('10.12.2026 – 31.12.2026'), findsOneWidget);
    await _press(tester, _l10n.groupAddStudentsSubmit(1));

    final preview = adapter.requests.firstWhere(
      (request) => request.path.endsWith('join-preview'),
    );
    expect(preview.path, '/StudentGroup/group/42/join-preview');
    expect(preview.queryParameters, {'studentId': 501});
    final post = _writes(adapter).single;
    expect(post.path, '/StudentGroup/group/42/students');
    expect(post.data, [501]);
    expect(post.queryParameters, {'firstPeriod': 'Lessons'});
    expect(find.text(_l10n.studentAddedToGroup), findsOneWidget);
  });

  testWidgets('leaving needs the reason', (tester) async {
    final adapter = await _open(
      tester,
      (context, _) => GroupLeaveSheet.show(
        context,
        groupId: 41,
        studentId: 501,
        studentName: 'Фотима Каримова',
      ),
      answer: (_) => {'statusCode': 200},
    );

    await letTheLastAlarmPass(tester);
    final played = recordSounds();
    await _press(tester, _l10n.groupLeaveSubmit);
    expect(find.text(_l10n.groupLeaveReasonMissing), findsOneWidget);
    expect(adapter.requests, isEmpty);
    expect(played, [AppSound.warning]);

    await tester.enterText(find.byType(TextFormField), '  Переезд ');
    await _press(tester, _l10n.groupLeaveSubmit);

    final put = adapter.requests.single;
    expect(put.path, '/StudentGroup/left-student-from-group/501/41');
    expect(put.queryParameters, {'leftReason': 'Переезд'});
    expect(find.text(_l10n.groupLeft), findsOneWidget);
    expect(played, [AppSound.warning, AppSound.removed]);
  });

  testWidgets('the discount starts from the current one and can be taken off', (
    tester,
  ) async {
    final adapter = await _open(
      tester,
      (context, _) =>
          GroupDiscountSheet.show(context, groupId: 41, student: _student),
      answer: (_) => {'statusCode': 200},
    );

    expect(find.text('100'), findsOneWidget);
    await tester.enterText(find.byType(TextFormField), '150,5');
    await _press(tester, _l10n.studentSaveSubmit);
    expect(adapter.requests.single.data, {
      'studentId': 501,
      'groupId': 41,
      'discountAmount': 150.5,
    });

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    await _press(tester, _l10n.groupDiscountRemove);
    expect(adapter.requests.last.method, 'DELETE');
    expect(adapter.requests.last.path, '/Discounts/87');
  });

  testWidgets('a paused subscription: both discount buttons say why nothing '
      'can be changed', (tester) async {
    final adapter = await _open(
      tester,
      (context, _) =>
          GroupDiscountSheet.show(context, groupId: 41, student: _student),
      readOnly: true,
      answer: (_) => {'statusCode': 200},
    );

    for (final label in [_l10n.studentSaveSubmit, _l10n.groupDiscountRemove]) {
      expect(
        tester
            .widget<AppButton>(
              find.ancestor(
                of: find.text(label),
                matching: find.byType(AppButton),
              ),
            )
            .locked,
        isTrue,
        reason: label,
      );
      await _press(tester, label);
    }
    expect(adapter.requests, isEmpty);
  });

  testWidgets('a wrong discount is not sent', (tester) async {
    final adapter = await _open(
      tester,
      (context, _) =>
          GroupDiscountSheet.show(context, groupId: 41, student: _student),
      answer: (_) => {'statusCode': 200},
    );

    await tester.enterText(find.byType(TextFormField), '');
    await _press(tester, _l10n.studentSaveSubmit);
    expect(find.text(_l10n.groupDiscountInvalid), findsOneWidget);
    expect(adapter.requests, isEmpty);
  });

  testWidgets('extra mentors: one is added, one is taken off after asking', (
    tester,
  ) async {
    final adapter = await _open(
      tester,
      (context, _) => GroupMentorsSheet.show(context, _group),
      overrides: [
        activeMentorOptionsProvider.overrideWith(
          (ref) async => const [
            MentorOption(
              id: 17,
              fullName: 'Рустам Назаров',
              hasActiveContract: true,
            ),
            MentorOption(
              id: 23,
              fullName: 'Саидова Мадина',
              hasActiveContract: true,
            ),
            MentorOption(
              id: 24,
              fullName: 'Одинаев Бахром',
              hasActiveContract: true,
            ),
          ],
        ),
      ],
      answer: (request) => request.method == 'GET'
          ? {
              'data': [
                {
                  'id': 58,
                  'mentorId': 23,
                  'mentorName': 'Саидова Мадина',
                  'isActive': true,
                },
              ],
            }
          : {'statusCode': 200},
    );

    expect(find.text('Саидова Мадина'), findsOneWidget);
    await tester.tap(find.text(_l10n.groupFormPick));
    await tester.pumpAndSettle();
    // The main teacher and those already in the group are not offered.
    expect(find.text('Рустам Назаров'), findsNothing);
    await tester.tap(find.text('Одинаев Бахром'));
    await tester.pumpAndSettle();
    final post = _writes(adapter).single;
    expect(post.path, '/MentorGroup/group/41/mentors');
    expect(post.data, [24]);

    await tester.tap(find.byTooltip(_l10n.groupMentorRemove));
    await tester.pumpAndSettle();
    expect(find.text(_l10n.groupMentorRemoveConfirm), findsOneWidget);
    await tester.tap(find.text(_l10n.groupMentorRemove).last);
    await tester.pumpAndSettle();
    final delete = _writes(adapter).last;
    expect(delete.method, 'DELETE');
    expect(delete.path, '/MentorGroup');
    expect(delete.queryParameters, {'id': 58});
  });

  testWidgets('a student who left is brought back from the menu', (
    tester,
  ) async {
    final adapter = await _open(
      tester,
      (context, ref) => openLeftStudentMenu(
        context,
        ref,
        groupId: 41,
        student: const LeftGroupStudent(studentId: 501, fullName: 'Фотима'),
      ),
      answer: (request) =>
          request.method == 'GET' ? {'data': _preview()} : {'statusCode': 200},
    );

    await tester.tap(find.text(_l10n.groupLeftBringBack));
    await tester.pumpAndSettle();
    // The sum is shown first, then the return is confirmed.
    await tester.tap(find.textContaining(_l10n.groupFirstPeriodFull));
    await tester.pumpAndSettle();
    await _press(tester, _l10n.groupLeftBringBack);
    final put = _writes(adapter).single;
    expect(put.path, '/StudentGroup/reverse-left-student-from-group/501/41');
    expect(put.queryParameters, {'firstPeriod': 'Full'});
    expect(find.text(_l10n.groupLeftBroughtBack), findsOneWidget);
    expect(find.byIcon(LucideIcons.undo2), findsNothing);
  });

  testWidgets('removing a student from the group asks first', (tester) async {
    final adapter = await _open(
      tester,
      (context, ref) =>
          openGroupStudentMenu(context, ref, groupId: 41, student: _student),
      answer: (_) => {'statusCode': 200},
    );

    await tester.tap(find.text(_l10n.groupStudentRemove));
    await tester.pumpAndSettle();
    expect(
      find.text(_l10n.groupStudentRemoveMessage('Фотима Каримова')),
      findsOneWidget,
    );
    await tester.tap(find.text(_l10n.groupStudentRemove).last);
    await tester.pumpAndSettle();

    final delete = adapter.requests.single;
    expect(delete.method, 'DELETE');
    expect(delete.path, '/StudentGroup/student/501/group/41');
    expect(find.text(_l10n.groupStudentRemoved), findsOneWidget);
  });
}
