import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/auth/auth_controller.dart';
import 'package:nizom_crm_mobile/core/center/selected_center_provider.dart';
import 'package:nizom_crm_mobile/core/enums/group_status.dart';
import 'package:nizom_crm_mobile/core/network/dio_client.dart';
import 'package:nizom_crm_mobile/core/permissions/role.dart';
import 'package:nizom_crm_mobile/core/subscription/subscription_provider.dart';
import 'package:nizom_crm_mobile/features/groups/domain/group.dart';
import 'package:nizom_crm_mobile/features/groups/domain/group_student.dart';
import 'package:nizom_crm_mobile/features/groups/presentation/providers/group_detail_provider.dart';
import 'package:nizom_crm_mobile/features/groups/presentation/providers/group_students_provider.dart';
import 'package:nizom_crm_mobile/features/groups/presentation/widgets/group_students_table.dart';
import 'package:nizom_crm_mobile/l10n/app_localizations_ru.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';

import '../../support/fake_http_adapter.dart';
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
  currentStudentsCount: 3,
  isCluster: false,
  status: GroupStatus.active,
  started: true,
);

const _students = [
  GroupStudent(studentId: 501, fullName: 'Фотима Каримова'),
  GroupStudent(studentId: 502, fullName: 'Рустам Шарипов'),
  GroupStudent(studentId: 503, fullName: 'Мадина Назарова'),
];

/// "Select", tick the students, "Move · N": the ticked ones go to another group in one request.
void main() {
  testWidgets('ticked students are moved together and the ticks go away', (
    tester,
  ) async {
    final adapter = FakeHttpAdapter((request) async {
      if (request.path == '/Group/paginated') {
        return jsonBody({
          'pageNumber': 1,
          'pageSize': 200,
          'totalPages': 1,
          'totalRecords': 2,
          'data': [
            {'id': 41, 'name': 'English A1', 'status': 0},
            {'id': 42, 'name': 'English A2', 'status': 0},
          ],
        });
      }
      if (request.path == '/StudentGroup/transfer/preview') {
        return jsonBody({
          'data': {
            'students': [
              for (final id in [501, 503])
                {
                  'studentId': id,
                  'studentName': 'Ученик $id',
                  'canTransfer': true,
                  'fingerprint': 'f$id',
                },
            ],
          },
        });
      }
      if (request.path == '/StudentGroup/transfer/confirm') {
        return jsonBody({
          'data': {'movedCount': 2},
        });
      }
      return jsonBody({}, statusCode: 404);
    });
    await tester.binding.setSurfaceSize(const Size(400, 1600));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await pumpApp(
      tester,
      const SingleChildScrollView(child: GroupStudentsTable(groupId: 41)),
      overrides: [
        dioProvider.overrideWithValue(fakeDio(adapter)),
        isReadOnlyProvider.overrideWithValue(false),
        currentRoleProvider.overrideWithValue(Role.manager),
        centerIdFilterProvider.overrideWithValue(null),
        groupDetailProvider.overrideWith((ref, id) async => _group),
        groupStudentsProvider.overrideWith((ref, id) async => _students),
      ],
    );
    await tester.pumpAndSettle();

    // Nothing ticked yet: the button is off.
    await tester.tap(find.text(_l10n.groupSelect));
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<AppButton>(
            find.widgetWithText(AppButton, _l10n.groupTransferSubmit),
          )
          .onPressed,
      isNull,
    );

    await tester.tap(find.text('Фотима Каримова'));
    await tester.tap(find.text('Мадина Назарова'));
    await tester.pumpAndSettle();
    final move = find.widgetWithText(AppButton, _l10n.groupTransferMany(2));
    expect(move, findsOneWidget);
    await tester.tap(move);
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text(_l10n.groupFormPick));
    await tester.tap(find.text(_l10n.groupFormPick));
    await tester.pumpAndSettle();
    await tester.tap(find.text('English A2'));
    await tester.pumpAndSettle();
    final submit = find.widgetWithText(AppButton, _l10n.groupTransferMany(2));
    await tester.ensureVisible(submit.last);
    await tester.tap(submit.last);
    await tester.pumpAndSettle();

    final confirm = adapter.requests.singleWhere(
      (r) => r.path == '/StudentGroup/transfer/confirm',
    );
    final body = confirm.data as Map;
    expect(body['targetGroupId'], 42);
    expect(
      [for (final item in body['items'] as List) (item as Map)['studentId']],
      [501, 503],
    );
    // The mode is over: "Select" is back, the move button is gone.
    expect(find.text(_l10n.groupSelect), findsOneWidget);
    expect(find.text(_l10n.groupTransferMany(2)), findsNothing);
  });

  testWidgets('"Select all" ticks everyone and "Cancel" drops the mode', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(400, 1600));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await pumpApp(
      tester,
      const SingleChildScrollView(child: GroupStudentsTable(groupId: 41)),
      overrides: [
        dioProvider.overrideWithValue(
          fakeDio(FakeHttpAdapter.json({}, statusCode: 404)),
        ),
        isReadOnlyProvider.overrideWithValue(false),
        currentRoleProvider.overrideWithValue(Role.manager),
        centerIdFilterProvider.overrideWithValue(null),
        groupDetailProvider.overrideWith((ref, id) async => _group),
        groupStudentsProvider.overrideWith((ref, id) async => _students),
      ],
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text(_l10n.groupSelect));
    await tester.pumpAndSettle();
    await tester.tap(find.text(_l10n.groupSelectAll));
    await tester.pumpAndSettle();
    expect(find.text(_l10n.groupTransferMany(3)), findsOneWidget);

    await tester.tap(find.text(_l10n.cancel));
    await tester.pumpAndSettle();
    expect(find.text(_l10n.groupSelect), findsOneWidget);
    expect(find.text(_l10n.groupSelectAll), findsNothing);
  });

  testWidgets('a finished group still moves students, but adds none', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(400, 1600));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await pumpApp(
      tester,
      const SingleChildScrollView(child: GroupStudentsTable(groupId: 41)),
      overrides: [
        dioProvider.overrideWithValue(
          fakeDio(FakeHttpAdapter.json({}, statusCode: 404)),
        ),
        isReadOnlyProvider.overrideWithValue(false),
        currentRoleProvider.overrideWithValue(Role.manager),
        centerIdFilterProvider.overrideWithValue(null),
        groupDetailProvider.overrideWith(
          (ref, id) async => _group.copyWith(status: GroupStatus.completed),
        ),
        groupStudentsProvider.overrideWith((ref, id) async => _students),
      ],
    );
    await tester.pumpAndSettle();

    expect(find.text(_l10n.groupSelect), findsOneWidget);
    expect(find.text(_l10n.groupAddStudents), findsNothing);
  });
}
