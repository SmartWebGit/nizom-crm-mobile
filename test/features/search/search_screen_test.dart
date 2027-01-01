import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/auth/auth_controller.dart';
import 'package:nizom_crm_mobile/core/center/selected_center_provider.dart';
import 'package:nizom_crm_mobile/core/navigation/app_modules.dart';
import 'package:nizom_crm_mobile/core/network/dio_client.dart';
import 'package:nizom_crm_mobile/core/permissions/role.dart';
import 'package:nizom_crm_mobile/core/subscription/subscription_provider.dart';
import 'package:nizom_crm_mobile/features/search/presentation/screens/search_screen.dart';
import 'package:nizom_crm_mobile/l10n/app_localizations_ru.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_action_key.dart';
import 'package:nizom_crm_mobile/shared/widgets/skeleton_tile_list.dart';

import '../../support/fake_http_adapter.dart';
import '../../support/routed_app.dart';

final _l10n = AppLocalizationsRu();

Map<String, Object?> _page(List<Map<String, Object?>> rows, {int? total}) => {
  'statusCode': 200,
  'pageNumber': 1,
  'pageSize': 5,
  'totalPages': 1,
  'totalRecords': total ?? rows.length,
  'data': rows,
};

/// What each list of the server answers; a list that is not named finds nobody.
typedef _Answers = Map<String, Future<ResponseBody> Function()>;

Future<({FakeHttpAdapter adapter, List<OpenedRoute> opened})> _pump(
  WidgetTester tester, {
  Role role = Role.admin,
  _Answers answers = const {},
}) async {
  final adapter = FakeHttpAdapter((options) async {
    final answer = answers[options.path];
    return answer == null ? jsonBody(_page(const [])) : await answer();
  });
  await tester.binding.setSurfaceSize(const Size(400, 1600));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  final opened = await pumpRoutedApp(
    tester,
    const SearchScreen(),
    scaffold: false,
    overrides: [
      dioProvider.overrideWithValue(fakeDio(adapter)),
      currentRoleProvider.overrideWithValue(role),
      isReadOnlyProvider.overrideWithValue(false),
      centerIdFilterProvider.overrideWithValue(null),
      effectiveCenterIdProvider.overrideWithValue(3),
    ],
  );
  return (adapter: adapter, opened: opened);
}

/// Types and lets the field's pause pass.
Future<void> _type(WidgetTester tester, String text) async {
  await tester.enterText(find.byType(EditableText), text);
  await tester.pump(const Duration(milliseconds: 500));
  await tester.pumpAndSettle();
}

const _student = {
  'id': 52,
  'fullName': 'Фаридун Эшонов',
  'phone': '992900101039',
};

void main() {
  testWidgets('before anything is typed: the quick actions, no request', (
    tester,
  ) async {
    final screen = await _pump(tester);

    expect(find.byType(AppActionKey), findsNWidgets(11));
    expect(find.text(_l10n.searchTypeMore), findsOneWidget);
    expect(find.text(_l10n.searchPages), findsNothing);

    // One letter narrows what the phone knows; the server is not asked yet.
    await _type(tester, 'д');
    expect(screen.adapter.requests, isEmpty);
    expect(find.text(_l10n.searchPages), findsOneWidget);
  });

  testWidgets('a screen is found by its name and opens on top', (tester) async {
    final screen = await _pump(tester);
    await _type(tester, 'должн');

    // The quick action and the screen of the debtors, nobody by that name on the server.
    expect(
      find.widgetWithText(AppActionKey, _l10n.quickDebtors),
      findsOneWidget,
    );
    expect(find.text(_l10n.optionsNothingFound), findsNothing);
    await tester.tap(find.text(_l10n.deskDebtsSection));
    await tester.pumpAndSettle();

    expect(screen.opened.single.location, AppRoutes.debtors);
  });

  testWidgets(
    'people and groups come from their own lists, a phone as digits',
    (tester) async {
      final screen = await _pump(
        tester,
        answers: {
          '/Student/filter': () async => jsonBody(_page([_student], total: 40)),
        },
      );
      await _type(tester, '+992 90 010');

      expect(
        {for (final request in screen.adapter.requests) request.path},
        {
          '/Student/filter',
          '/candidates',
          '/Group/paginated',
          '/ClusterGroup/filter',
          '/Mentor/paginated',
          '/Employees',
        },
      );
      final students = screen.adapter.requests.firstWhere(
        (request) => request.path == '/Student/filter',
      );
      expect(students.queryParameters['search'], '99290010');
      expect(find.text('Фаридун Эшонов'), findsOneWidget);
      // There are more of them: say so instead of cutting silently.
      expect(find.text(_l10n.searchMore(1, 40)), findsOneWidget);

      await tester.tap(find.text('Фаридун Эшонов'));
      await tester.pumpAndSettle();
      expect(screen.opened.single.location, AppRoutes.studentCard(52));
    },
  );

  testWidgets('one list fails: its own card with "Retry", the others stay', (
    tester,
  ) async {
    var failing = true;
    await _pump(
      tester,
      answers: {
        '/Student/filter': () async => jsonBody(_page([_student])),
        '/Mentor/paginated': () async => failing
            ? jsonBody({'statusCode': 500}, statusCode: 500)
            : jsonBody(_page(const [])),
      },
    );
    await _type(tester, 'фар');

    expect(find.text('Фаридун Эшонов'), findsOneWidget);
    expect(find.text(_l10n.mentorsTitle), findsOneWidget);
    failing = false;
    await tester.tap(find.text(_l10n.retry));
    await tester.pumpAndSettle();

    expect(find.text(_l10n.mentorsTitle), findsNothing);
    expect(find.text('Фаридун Эшонов'), findsOneWidget);
  });

  testWidgets('nothing anywhere: one line says so', (tester) async {
    await _pump(tester);
    await _type(tester, 'ъъъ');

    expect(find.text(_l10n.optionsNothingFound), findsOneWidget);
    expect(find.byType(SkeletonTileList), findsNothing);
  });

  testWidgets('the rows found before stay while the next ones load', (
    tester,
  ) async {
    var slow = false;
    await _pump(
      tester,
      answers: {
        '/Student/filter': () async {
          if (slow) await Future<void>.delayed(const Duration(seconds: 2));
          return jsonBody(_page([_student]));
        },
      },
    );
    await _type(tester, 'фар');
    slow = true;
    await tester.enterText(find.byType(EditableText), 'фари');
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.text('Фаридун Эшонов'), findsOneWidget);
    expect(find.byType(SkeletonTileList), findsNothing);
    // The answer comes, and its rows take the place of the old ones.
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
    expect(find.text('Фаридун Эшонов'), findsOneWidget);
  });
}
