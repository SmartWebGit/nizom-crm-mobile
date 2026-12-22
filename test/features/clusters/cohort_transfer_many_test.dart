import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/auth/auth_controller.dart';
import 'package:nizom_crm_mobile/core/network/dio_client.dart';
import 'package:nizom_crm_mobile/core/permissions/role.dart';
import 'package:nizom_crm_mobile/core/subscription/subscription_provider.dart';
import 'package:nizom_crm_mobile/features/clusters/domain/cluster_group.dart';
import 'package:nizom_crm_mobile/features/clusters/domain/cohort_student.dart';
import 'package:nizom_crm_mobile/features/clusters/domain/named_item.dart';
import 'package:nizom_crm_mobile/features/clusters/presentation/providers/cohort_providers.dart';
import 'package:nizom_crm_mobile/features/clusters/presentation/widgets/cohort_students_block.dart';
import 'package:nizom_crm_mobile/features/clusters/presentation/widgets/cohort_transfer_sheet.dart';
import 'package:nizom_crm_mobile/l10n/app_localizations_ru.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';

import '../../support/fake_http_adapter.dart';
import '../../support/test_app.dart';

final _l10n = AppLocalizationsRu();

const _students = [
  CohortStudent(studentId: 11, studentName: 'Фотима Каримова'),
  CohortStudent(studentId: 12, studentName: 'Рустам Шарипов'),
  CohortStudent(studentId: 13, studentName: 'Мадина Назарова'),
];

final _options = [
  cohortOptionsProvider.overrideWith(
    (ref) async => const [
      NamedItem(id: 7, name: 'Kids 1'),
      NamedItem(id: 8, name: 'Kids 2'),
    ],
  ),
];

/// Several ticked students of a cluster group go to another group in one transfer.
void main() {
  Future<void> pickTarget(WidgetTester tester) async {
    await tester.ensureVisible(find.text(_l10n.groupFormPick));
    await tester.tap(find.text(_l10n.groupFormPick), warnIfMissed: false);
    await tester.pumpAndSettle();
    // The group the students leave is not offered.
    expect(find.text('Kids 1'), findsNothing);
    await tester.tap(find.text('Kids 2'));
    await tester.pumpAndSettle();
  }

  Future<FakeHttpAdapter> openSheet(
    WidgetTester tester,
    FakeHttpAdapter adapter,
  ) async {
    await tester.binding.setSurfaceSize(const Size(400, 1400));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await pumpApp(
      tester,
      Builder(
        builder: (context) => TextButton(
          onPressed: () => CohortTransferSheet.showMany(
            context,
            cohortId: 7,
            studentIds: const [11, 12, 13],
          ),
          child: const Text('open'),
        ),
      ),
      overrides: [
        dioProvider.overrideWithValue(fakeDio(adapter)),
        isReadOnlyProvider.overrideWithValue(false),
        currentRoleProvider.overrideWithValue(Role.manager),
        ..._options,
      ],
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    return adapter;
  }

  testWidgets('the ticked students are previewed and moved together', (
    tester,
  ) async {
    Map<String, Object?> student(int id, {bool can = true}) => {
      'studentId': id,
      'studentName': 'Ученик $id',
      'canTransfer': can,
      'warnings': can ? <String>[] : ['STUDENT_ALREADY_IN_TARGET'],
      'fingerprint': can ? 'f$id' : null,
    };
    final adapter = FakeHttpAdapter((request) async {
      if (request.path.endsWith('/preview')) {
        return jsonBody({
          'data': {
            'students': [student(11), student(12), student(13, can: false)],
          },
        });
      }
      return jsonBody({
        'data': {
          'movedCount': 2,
          'students': [
            {'targetShortfall': 0},
            {'targetShortfall': 40},
          ],
        },
      });
    });
    await openSheet(tester, adapter);

    expect(find.text(_l10n.studentsCount(3)), findsOneWidget);
    await pickTarget(tester);
    expect(find.text(_l10n.transferCannot), findsOneWidget);
    expect(find.text(_l10n.transferWarnAlreadyInTarget), findsOneWidget);
    // Only those who can move are counted on the button and sent.
    final submit = find.widgetWithText(AppButton, _l10n.groupTransferMany(2));
    await tester.ensureVisible(submit);
    await tester.tap(submit);
    await tester.pumpAndSettle();

    final [preview, confirm] = [
      for (final request in adapter.requests)
        if (request.method == 'POST') request,
    ];
    expect(preview.path, '/ClusterGroup/transfer/preview');
    expect(preview.data, {
      'sourceClusterGroupId': 7,
      'targetClusterGroupId': 8,
      'studentIds': [11, 12, 13],
    });
    expect(confirm.path, '/ClusterGroup/transfer/confirm');
    expect(
      [
        for (final item in (confirm.data as Map)['items'] as List)
          (item as Map)['studentId'],
      ],
      [11, 12],
    );
    expect(find.textContaining(_l10n.transferDoneShort(1)), findsOneWidget);
  });

  Future<void> showList(
    WidgetTester tester,
    List<CohortStudent> students,
  ) async {
    final cohort = ClusterGroup.fromJson({'id': 7, 'name': 'Kids 1'});
    await tester.binding.setSurfaceSize(const Size(400, 1600));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await pumpApp(
      tester,
      SingleChildScrollView(child: CohortStudentsBlock(cohort: cohort)),
      overrides: [
        isReadOnlyProvider.overrideWithValue(false),
        cohortStudentsProvider.overrideWith((ref, id) async => students),
        cohortLeftStudentsProvider.overrideWith(
          (ref, id) async => const <CohortStudent>[],
        ),
      ],
    );
    await tester.pumpAndSettle();
  }

  testWidgets('the list: one student has nothing to select', (tester) async {
    await showList(tester, _students.take(1).toList());
    expect(find.text(_l10n.groupSelect), findsNothing);
  });

  testWidgets('the list: "Select all" ticks everyone, "Cancel" drops it', (
    tester,
  ) async {
    await showList(tester, _students);
    await tester.tap(find.text(_l10n.groupSelect));
    await tester.pumpAndSettle();
    await tester.tap(find.text(_l10n.groupSelectAll));
    await tester.pumpAndSettle();
    expect(find.text(_l10n.groupTransferMany(3)), findsOneWidget);
    // While ticking, the "Add students" button steps aside.
    expect(find.text(_l10n.groupAddStudents), findsNothing);

    await tester.tap(find.text(_l10n.cancel));
    await tester.pumpAndSettle();
    expect(find.text(_l10n.groupSelect), findsOneWidget);
    expect(find.text(_l10n.groupAddStudents), findsOneWidget);
  });
}
