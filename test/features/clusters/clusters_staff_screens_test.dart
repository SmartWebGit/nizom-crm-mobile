import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/auth/auth_controller.dart';
import 'package:nizom_crm_mobile/core/center/selected_center_provider.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/navigation/app_modules.dart';
import 'package:nizom_crm_mobile/core/network/dio_client.dart';
import 'package:nizom_crm_mobile/core/permissions/role.dart';
import 'package:nizom_crm_mobile/core/subscription/subscription_provider.dart';
import 'package:nizom_crm_mobile/core/theme/app_theme.dart';
import 'package:nizom_crm_mobile/features/clusters/presentation/screens/cluster_group_create_screen.dart';
import 'package:nizom_crm_mobile/features/clusters/presentation/screens/cluster_group_screen.dart';
import 'package:nizom_crm_mobile/features/clusters/presentation/screens/cluster_screen.dart';
import 'package:nizom_crm_mobile/features/clusters/presentation/screens/clusters_screen.dart';
import 'package:nizom_crm_mobile/features/clusters/presentation/screens/staff_cluster_groups_screen.dart';
import 'package:nizom_crm_mobile/l10n/app_localizations_ru.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_toast.dart';

import '../../support/app_fonts.dart';
import '../../support/fake_http_adapter.dart';
import 'support/cluster_samples.dart';

final _l10n = AppLocalizationsRu();

/// The screen's own list (a field can have its own scrollable inside).
final _mainScroll = find.byType(Scrollable).first;

Map<String, dynamic> _page(List<Object> data) => {
  'pageNumber': 1,
  'pageSize': 20,
  'totalPages': 1,
  'totalRecords': data.length,
  'data': data,
};

final _clusterJson = {
  'id': 2,
  'name': 'Медицина',
  'durationInMonth': 10,
  'price': 1200,
  'status': 0,
  'centerId': 1,
  'subjects': [
    {'subjectId': 3, 'subjectName': 'Физика', 'hasGroup': true},
    {'subjectId': 4, 'subjectName': 'Биология'},
  ],
};

/// The server of these tests: a cluster (2), a cluster group (4) and its students.
Future<ResponseBody> _server(RequestOptions options) async {
  final path = options.path;
  return jsonBody(switch (path) {
    '/Cluster/filter' => _page([_clusterJson]),
    '/Cluster/2' => {'data': _clusterJson},
    '/Cluster/simple' => _page([
      {'id': 2, 'name': 'Медицина'},
    ]),
    '/ClusterGroup/filter' => _page([clusterJson()]),
    '/ClusterGroup/4' => {'data': clusterJson()},
    '/ClusterGroup/4/students' => _page([
      {'studentId': 15, 'studentName': 'Алиев Бобур', 'phoneNumber': '900'},
    ]),
    '/ClusterGroup/4/left-students' => _page([
      {
        'studentId': 16,
        'studentName': 'Саидова Нигина',
        'isLeft': true,
        'leftReason': 'переехала',
      },
    ]),
    _ => _page([]),
  });
}

Future<FakeHttpAdapter> _pump(
  WidgetTester tester,
  String location, {
  Role role = Role.admin,
}) async {
  tester.view
    ..devicePixelRatio = 1
    ..physicalSize = const Size(360, 900);
  addTearDown(tester.view.reset);

  final adapter = FakeHttpAdapter(_server);
  final router = GoRouter(
    initialLocation: location,
    routes: [
      GoRoute(
        path: AppRoutes.clusters,
        builder: (_, _) => const ClustersScreen(),
        routes: [
          GoRoute(
            path: ':id',
            builder: (_, state) => ClusterScreen(
              clusterId: int.parse(state.pathParameters['id']!),
            ),
          ),
        ],
      ),
      GoRoute(
        path: AppRoutes.cohorts,
        builder: (_, _) => const StaffClusterGroupsScreen(),
        routes: [
          GoRoute(
            path: 'create',
            builder: (_, state) => ClusterGroupCreateScreen(
              clusterId: int.tryParse(
                state.uri.queryParameters['clusterId'] ?? '',
              ),
            ),
          ),
          GoRoute(
            path: ':id',
            builder: (_, state) => ClusterGroupScreen(
              clusterGroupId: int.parse(state.pathParameters['id']!),
            ),
          ),
        ],
      ),
      GoRoute(
        path: '${AppRoutes.groups}/:id',
        builder: (_, state) =>
            Scaffold(body: Text('group ${state.pathParameters['id']}')),
      ),
    ],
  );
  addTearDown(router.dispose);

  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        currentRoleProvider.overrideWithValue(role),
        isReadOnlyProvider.overrideWithValue(false),
        centerIdFilterProvider.overrideWithValue(null),
        effectiveCenterIdProvider.overrideWithValue(1),
        dioProvider.overrideWithValue(fakeDio(adapter)),
      ],
      child: MaterialApp.router(
        theme: AppTheme.light,
        locale: AppLocales.ru,
        supportedLocales: AppLocales.supported,
        localizationsDelegates: AppLocales.delegates,
        builder: (_, child) => AppToastHost(child: child!),
        routerConfig: router,
      ),
    ),
  );
  await tester.pumpAndSettle();
  return adapter;
}

void main() {
  setUpAll(loadAppFonts);

  testWidgets('the clusters: a row per cluster, "+" for the staff', (
    tester,
  ) async {
    await _pump(tester, AppRoutes.clusters);

    expect(find.text(_l10n.clustersCatalogTitle), findsOneWidget);
    expect(find.text('Медицина'), findsOneWidget);
    expect(find.byTooltip(_l10n.clustersCreateTitle), findsOneWidget);

    await tester.tap(find.text('Медицина'));
    await tester.pumpAndSettle();
    expect(find.byType(ClusterScreen), findsOneWidget);
  });

  testWidgets('the clusters are filtered by length, whatever the folder', (
    tester,
  ) async {
    final adapter = await _pump(tester, AppRoutes.clusters);
    await tester.tap(find.text(_l10n.coursesFilterDuration));
    await tester.pumpAndSettle();
    final tenMonths = find.text(_l10n.coursesMonths(10));
    await tester.ensureVisible(tenMonths.last);
    await tester.tap(tenMonths.last);
    await tester.pumpAndSettle();
    expect(adapter.requests.last.path, '/Cluster/filter');
    expect(adapter.requests.last.queryParameters['DurationInMonth'], 10);

    await tester.tap(find.text(_l10n.groupsTabDone));
    await tester.pumpAndSettle();
    expect(adapter.requests.last.queryParameters['DurationInMonth'], 10);
  });

  testWidgets('a cluster: facts, the subject menu and its cluster groups', (
    tester,
  ) async {
    await _pump(tester, AppRoutes.cluster(2));

    expect(find.text('Медицина'), findsWidgets);
    expect(find.text('Физика'), findsOneWidget);
    expect(find.text('Биология'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Кластер 5'),
      200,
      scrollable: _mainScroll,
    );
    expect(find.text('Кластер 5'), findsOneWidget);
  });

  testWidgets('the staff cluster groups open one by tap', (tester) async {
    final adapter = await _pump(tester, AppRoutes.cohorts);

    expect(find.text(_l10n.clustersCohortsTitle), findsOneWidget);
    expect(find.text('Кластер 5'), findsOneWidget);
    expect(
      adapter.requests.any((r) => r.path == '/ClusterGroup/filter'),
      isTrue,
    );

    await tester.tap(find.text('Кластер 5'));
    await tester.pumpAndSettle();
    expect(find.byType(ClusterGroupScreen), findsOneWidget);
  });

  testWidgets('a new cluster group: subgroups come from the cluster; '
      'nothing is sent while something is missing', (tester) async {
    final adapter = await _pump(tester, AppRoutes.cohortCreateFor(2));

    expect(find.text(_l10n.clustersCohortCreateTitle), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Биология'),
      200,
      scrollable: _mainScroll,
    );
    expect(find.text('Физика'), findsOneWidget);
    expect(find.text(_l10n.clustersCohortSubgroupIncomplete), findsNWidgets(2));

    final submit = find.text(_l10n.clustersCohortCreateSubmit);
    await tester.scrollUntilVisible(submit, 200, scrollable: _mainScroll);
    await tester.tap(submit);
    await tester.pumpAndSettle();

    expect(adapter.requests.where((r) => r.method == 'POST'), isEmpty);
    await tester.scrollUntilVisible(
      find.text(_l10n.clustersCohortNameMissing),
      -200,
      scrollable: _mainScroll,
    );
    expect(find.text(_l10n.clustersCohortNameMissing), findsOneWidget);
  });

  testWidgets('a cluster group for the staff: launch, students, menus', (
    tester,
  ) async {
    await _pump(tester, AppRoutes.cohort(4));

    expect(find.text(_l10n.clustersFactLaunch), findsOneWidget);
    expect(find.text(_l10n.clustersLaunched), findsOneWidget);
    expect(find.text(_l10n.clusterFactMine), findsNothing);
    expect(find.byTooltip(_l10n.clustersCohortMore), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Алиев Бобур'),
      200,
      scrollable: _mainScroll,
    );
    expect(find.text('Алиев Бобур'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Саидова Нигина'),
      200,
      scrollable: _mainScroll,
    );
    expect(find.text(_l10n.clustersLeftTitle), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Физика'),
      -200,
      scrollable: _mainScroll,
    );
    await tester.tap(find.text('Физика'));
    await tester.pumpAndSettle();
    expect(find.text(_l10n.clustersSubgroupOpen), findsOneWidget);
    expect(find.text(_l10n.groupSchedule), findsOneWidget);
    expect(find.text(_l10n.clustersWhoTaught), findsOneWidget);
    // It has lessons ahead: nothing to renew.
    expect(find.text(_l10n.clustersExtendTerm), findsNothing);

    await tester.tap(find.text(_l10n.clustersSubgroupOpen));
    await tester.pumpAndSettle();
    expect(find.text('group 120'), findsOneWidget);
  });

  testWidgets('a mentor gets none of the staff tools on the same screen', (
    tester,
  ) async {
    await _pump(tester, AppRoutes.cohort(4), role: Role.mentor);

    expect(find.byTooltip(_l10n.clustersCohortMore), findsNothing);
    expect(find.text(_l10n.clustersFactLaunch), findsNothing);
    expect(find.text(_l10n.clustersSubgroupAdd), findsNothing);
  });
}
