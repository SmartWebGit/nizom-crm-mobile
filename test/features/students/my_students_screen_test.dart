import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/features/groups/domain/group.dart';
import 'package:nizom_crm_mobile/features/groups/presentation/providers/my_groups_provider.dart';
import 'package:nizom_crm_mobile/features/students/data/students_repository.dart';
import 'package:nizom_crm_mobile/features/students/presentation/screens/my_students_screen.dart';
import 'package:nizom_crm_mobile/l10n/app_localizations_ru.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_tile.dart';

import '../../support/fake_http_adapter.dart';
import '../../support/test_app.dart';

final _l10n = AppLocalizationsRu();

Future<FakeHttpAdapter> _pump(
  WidgetTester tester,
  List<Map<String, Object?>> students,
) async {
  final adapter = FakeHttpAdapter.json({
    'pageNumber': 1,
    'pageSize': 20,
    'totalPages': 1,
    'totalRecords': students.length,
    'data': students,
  });
  await pumpApp(
    tester,
    const MyStudentsScreen(),
    scaffold: false,
    overrides: [
      studentsRepositoryProvider.overrideWithValue(
        StudentsRepository(fakeDio(adapter)),
      ),
      myGroupsProvider.overrideWith(
        (ref) async => [
          Group.fromJson({'id': 12, 'name': 'DESIGN 3/1'}),
        ],
      ),
    ],
  );
  return adapter;
}

void main() {
  testWidgets('lists the students with their groups; only a student of '
      "the mentor's group opens", (tester) async {
    await _pump(tester, [
      {
        'id': 52,
        'fullName': 'Фаридун Эшонов',
        'groups': [
          {'id': 12, 'name': 'DESIGN 3/1', 'type': 'Group'},
          {'id': 4, 'name': 'К5 1', 'type': 'ClusterGroup'},
        ],
      },
      {
        'id': 53,
        'fullName': 'Мадина Каримова',
        'groups': [
          {'id': 11, 'name': 'Other', 'type': 'Group'},
        ],
      },
    ]);

    expect(find.text(_l10n.myStudentsTitle), findsOneWidget);
    expect(find.text('Фаридун Эшонов'), findsOneWidget);
    expect(find.text('DESIGN 3/1 · К5 1'), findsOneWidget);
    final tiles = tester.widgetList<AppTile>(find.byType(AppTile)).toList();
    expect([for (final tile in tiles) tile.onTap != null], [true, false]);
  });

  testWidgets('no students: the empty message', (tester) async {
    await _pump(tester, const []);
    expect(find.text(_l10n.myStudentsEmpty), findsOneWidget);
  });

  testWidgets('the search goes to the server', (tester) async {
    final adapter = await _pump(tester, const []);
    await tester.enterText(find.byType(EditableText), 'Фар');
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    expect(adapter.requests.last.queryParameters['search'], 'Фар');
  });
}
