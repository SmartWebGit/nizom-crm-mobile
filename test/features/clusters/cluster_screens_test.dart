import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/auth/auth_controller.dart';
import 'package:nizom_crm_mobile/core/enums/group_status.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/navigation/app_modules.dart';
import 'package:nizom_crm_mobile/core/network/api_exception.dart';
import 'package:nizom_crm_mobile/core/network/dio_client.dart';
import 'package:nizom_crm_mobile/core/permissions/role.dart';
import 'package:nizom_crm_mobile/core/theme/app_theme.dart';
import 'package:nizom_crm_mobile/features/clusters/data/cluster_groups_repository.dart';
import 'package:nizom_crm_mobile/features/clusters/domain/cluster_group.dart';
import 'package:nizom_crm_mobile/features/clusters/presentation/providers/my_group_ids_provider.dart';
import 'package:nizom_crm_mobile/features/clusters/presentation/screens/cluster_group_screen.dart';
import 'package:nizom_crm_mobile/features/clusters/presentation/screens/cluster_groups_screen.dart';
import 'package:nizom_crm_mobile/features/clusters/presentation/widgets/cluster_group_card.dart';
import 'package:nizom_crm_mobile/l10n/app_localizations_ru.dart';
import 'package:nizom_crm_mobile/shared/models/paginated_response.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_toast.dart';
import 'package:nizom_crm_mobile/shared/widgets/dashed_border.dart';
import 'package:nizom_crm_mobile/shared/widgets/error_state.dart';

import '../../support/app_fonts.dart';
import 'support/cluster_samples.dart';

final _l10n = AppLocalizationsRu();

class _Clusters extends ClusterGroupsRepository {
  _Clusters(this.cluster) : super(Dio());

  /// `null`: every request fails.
  final ClusterGroup? cluster;
  final List<GroupStatus?> asked = [];

  static const _failure = ApiException(kind: ApiErrorKind.noConnection);

  @override
  Future<PaginatedResponse<ClusterGroup>> getPage({
    required int pageNumber,
    required int pageSize,
    String? name,
    GroupStatus? status,
    int? centerId,
    int? clusterId,
  }) async {
    asked.add(status);
    final found = cluster ?? (throw _failure);
    final data = found.status == status ? [found] : <ClusterGroup>[];
    return PaginatedResponse<ClusterGroup>(
      pageNumber: 1,
      pageSize: pageSize,
      totalPages: 1,
      totalRecords: data.length,
      data: data,
    );
  }

  @override
  Future<ClusterGroup> getById(int id) async => cluster ?? (throw _failure);
}

/// Opens [location]; `null` for [mine]: the list of own groups fails.
Future<_Clusters> _pump(
  WidgetTester tester, {
  required String location,
  ClusterGroup? cluster,
  Set<int>? mine,
  Locale locale = AppLocales.ru,
  ThemeData? theme,
  double textScale = 1,
}) async {
  tester.view
    ..devicePixelRatio = 1
    ..physicalSize = const Size(360, 900);
  addTearDown(tester.view.reset);
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

  final repository = _Clusters(cluster);
  final router = GoRouter(
    initialLocation: location,
    routes: [
      GoRoute(
        path: AppRoutes.clusterGroups,
        builder: (_, _) => const Scaffold(body: ClusterGroupsScreen()),
        routes: [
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
        currentRoleProvider.overrideWithValue(Role.mentor),
        dioProvider.overrideWithValue(Dio()),
        clusterGroupsRepositoryProvider.overrideWithValue(repository),
        myGroupIdsProvider.overrideWith(
          (ref) async => mine ?? (throw _Clusters._failure),
        ),
      ],
      child: MaterialApp.router(
        theme: theme ?? AppTheme.light,
        locale: locale,
        supportedLocales: AppLocales.supported,
        localizationsDelegates: AppLocales.delegates,
        builder: (_, child) => AppToastHost(child: child!),
        routerConfig: router,
      ),
    ),
  );
  await tester.pumpAndSettle();
  return repository;
}

ClusterGroup _cluster([List<Map<String, dynamic>>? subgroups]) =>
    ClusterGroup.fromJson(clusterJson(subgroups: subgroups));

void main() {
  // The test font is much wider and says nothing about what fits.
  setUpAll(loadAppFonts);

  group('list', () {
    testWidgets('a card: program, own subjects, counts; tabs by status', (
      tester,
    ) async {
      final repository = await _pump(
        tester,
        location: AppRoutes.clusterGroups,
        cluster: _cluster(),
        mine: {120},
      );

      expect(find.text(_l10n.clustersMineTitle), findsOneWidget);
      expect(find.text('Кластер 5'), findsOneWidget);
      expect(find.textContaining('Медицина · '), findsOneWidget);
      // Second line of the card's subtitle, under the program and dates.
      expect(
        find.textContaining(_l10n.clusterYouTeach('Физика')),
        findsOneWidget,
      );
      expect(find.text(_l10n.studentsCount(24)), findsOneWidget);
      expect(find.text(_l10n.clusterGroupsCount(2)), findsOneWidget);
      expect(find.text('${_l10n.groupsTabActive} · 1'), findsOneWidget);

      await tester.ensureVisible(find.text(_l10n.groupsTabDone));
      await tester.pumpAndSettle();
      await tester.tap(find.text(_l10n.groupsTabDone));
      await tester.pumpAndSettle();

      expect(repository.asked, [GroupStatus.active, GroupStatus.completed]);
      expect(find.byType(ClusterGroupCard), findsNothing);
      expect(find.text(_l10n.clustersEmpty), findsOneWidget);
    });

    testWidgets("only an own subject's block is a warning on the card", (
      tester,
    ) async {
      final cluster = _cluster([
        subgroupJson(120, 'Физика'),
        subgroupJson(121, 'Химия', status: 2, expired: true),
      ]);
      await _pump(
        tester,
        location: AppRoutes.clusterGroups,
        cluster: cluster,
        mine: {120},
      );
      expect(find.text(_l10n.clusterBlockOver), findsNothing);

      await tester.pumpWidget(const SizedBox());
      await _pump(
        tester,
        location: AppRoutes.clusterGroups,
        cluster: cluster,
        mine: {121},
      );
      expect(find.text(_l10n.clusterBlockOver), findsOneWidget);
    });

    testWidgets('a tap opens the cluster', (tester) async {
      await _pump(
        tester,
        location: AppRoutes.clusterGroups,
        cluster: _cluster(),
        mine: {120},
      );
      await tester.tap(find.byType(ClusterGroupCard));
      await tester.pumpAndSettle();
      expect(find.byType(ClusterGroupScreen), findsOneWidget);
    });

    testWidgets('an error says so and offers to retry', (tester) async {
      await _pump(tester, location: AppRoutes.clusterGroups, mine: {120});
      expect(find.byType(ErrorState), findsOneWidget);
      expect(find.text(_l10n.retry), findsOneWidget);
    });
  });

  group('cluster', () {
    testWidgets('an own group opens, another one is locked', (tester) async {
      await _pump(
        tester,
        location: AppRoutes.clusterGroup(4),
        // Chemistry is mine: it goes first though the server has it second.
        cluster: _cluster(),
        mine: {121},
      );

      expect(find.text(_l10n.clusterBadge), findsOneWidget);
      expect(
        find.text(
          '${_l10n.clusterGroupsCount(2)} · ${_l10n.studentsCount(24)}'
          ' · Медицина',
        ),
        findsOneWidget,
      );
      expect(find.text(_l10n.clusterMine), findsOneWidget);
      expect(find.byType(DashedBorder), findsOneWidget);
      expect(find.byIcon(LucideIcons.lock), findsOneWidget);
      expect(find.text(_l10n.clusterLockedNote), findsOneWidget);
      expect(
        tester.getTopLeft(find.text('Химия')).dy,
        lessThan(tester.getTopLeft(find.text('Физика')).dy),
      );

      await tester.tap(find.text('Физика'));
      await tester.pumpAndSettle();
      expect(find.text('group 120'), findsNothing);

      await tester.tap(find.text('Химия'));
      await tester.pumpAndSettle();
      expect(find.text('group 121'), findsOneWidget);
    });

    testWidgets('when own groups are unknown nothing is locked', (
      tester,
    ) async {
      await _pump(
        tester,
        location: AppRoutes.clusterGroup(4),
        cluster: _cluster(),
      );
      expect(find.byIcon(LucideIcons.lock), findsNothing);
      expect(find.text(_l10n.clusterMine), findsNothing);
      expect(find.text(_l10n.clusterLockedNote), findsNothing);

      await tester.tap(find.text('Физика'));
      await tester.pumpAndSettle();
      expect(find.text('group 120'), findsOneWidget);
    });

    testWidgets('a group that was never activated only says so', (
      tester,
    ) async {
      await _pump(
        tester,
        location: AppRoutes.clusterGroup(4),
        cluster: _cluster([
          subgroupJson(120, 'Физика', status: 1, expired: true),
        ]),
        mine: {120},
      );
      expect(find.text(_l10n.clusterBlockOver), findsNothing);

      await tester.tap(find.text('Физика'));
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.text(_l10n.clusterNotActivated), findsOneWidget);
      expect(find.text('group 120'), findsNothing);
      await tester.pumpAndSettle(const Duration(seconds: 3));
    });

    testWidgets('a group whose block is over warns and still opens', (
      tester,
    ) async {
      await _pump(
        tester,
        location: AppRoutes.clusterGroup(4),
        cluster: _cluster([
          subgroupJson(120, 'Физика', status: 2, expired: true),
        ]),
        mine: {120},
      );
      expect(find.text(_l10n.clusterBlockOver), findsOneWidget);

      await tester.tap(find.text('Физика'));
      await tester.pumpAndSettle();
      expect(find.text('group 120'), findsOneWidget);
    });

    testWidgets('a cluster without groups', (tester) async {
      await _pump(
        tester,
        location: AppRoutes.clusterGroup(4),
        cluster: _cluster(const []),
        mine: {120},
      );
      expect(find.text(_l10n.clusterNoSubgroups), findsOneWidget);
    });

    testWidgets('an error offers to retry', (tester) async {
      await _pump(tester, location: AppRoutes.clusterGroup(4), mine: {120});
      expect(find.byType(ErrorState), findsOneWidget);
    });
  });

  for (final locale in AppLocales.supported) {
    for (final dark in [false, true]) {
      testWidgets('fits 360 with a 1.3 text ($locale, dark: $dark)', (
        tester,
      ) async {
        for (final location in [
          AppRoutes.clusterGroups,
          AppRoutes.clusterGroup(4),
        ]) {
          await _pump(
            tester,
            location: location,
            cluster: _cluster([
              subgroupJson(120, 'Физика', status: 2, expired: true),
              subgroupJson(121, 'Химия'),
            ]),
            mine: {120},
            locale: locale,
            theme: dark ? AppTheme.dark : AppTheme.light,
            textScale: 1.3,
          );
          expect(tester.takeException(), isNull);
          await tester.pumpWidget(const SizedBox());
        }
      });
    }
  }
}
