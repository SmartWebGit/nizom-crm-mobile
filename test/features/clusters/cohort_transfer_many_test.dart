import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/network/dio_client.dart';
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

/// Several ticked students of a cluster group go to another group in one request.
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
        ..._options,
      ],
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    return adapter;
  }

  testWidgets('the ticked students are sent together; the summary is shown', (
    tester,
  ) async {
    final adapter = FakeHttpAdapter.json({
      'message': 'Переведено: 3. Решите вручную: Фотима (разница +100)',
    });
    await openSheet(tester, adapter);

    expect(find.text(_l10n.studentsCount(3)), findsOneWidget);
    await pickTarget(tester);
    await tester.tap(
      find.widgetWithText(AppButton, _l10n.groupTransferMany(3)),
    );
    await tester.pumpAndSettle();

    final post = adapter.requests.singleWhere((r) => r.method == 'POST');
    expect(post.path, '/ClusterGroup/transfer');
    expect(post.queryParameters.containsKey('firstPeriod'), isFalse);
    expect(post.data, {
      'sourceClusterGroupId': 7,
      'targetClusterGroupId': 8,
      'studentIds': [11, 12, 13],
    });
    expect(find.textContaining('Решите вручную'), findsOneWidget);
  });

  testWidgets('a group started today asks how the first period is paid', (
    tester,
  ) async {
    var asked = false;
    final adapter = FakeHttpAdapter((request) async {
      if (!asked) {
        asked = true;
        return jsonBody({
          'code': 'JOIN_FIRST_PERIOD_REQUIRED',
        }, statusCode: 400);
      }
      return jsonBody({'statusCode': 200});
    });
    await openSheet(tester, adapter);
    await pickTarget(tester);
    final submit = find.widgetWithText(AppButton, _l10n.groupTransferMany(3));
    await tester.tap(submit);
    await tester.pumpAndSettle();

    // Nothing is sent again until the way is chosen.
    expect(find.text(_l10n.groupFirstPeriodFull), findsOneWidget);
    expect(tester.widget<AppButton>(submit).onPressed, isNull);
    await tester.tap(find.text(_l10n.groupFirstPeriodLessons));
    await tester.pumpAndSettle();
    await tester.tap(submit);
    await tester.pumpAndSettle();

    final posts = adapter.requests.where((r) => r.method == 'POST').toList();
    expect(posts, hasLength(2));
    expect(posts.last.queryParameters['firstPeriod'], 'Lessons');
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
