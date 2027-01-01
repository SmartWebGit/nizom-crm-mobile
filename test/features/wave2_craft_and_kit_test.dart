import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/navigation/app_modules.dart';
import 'package:nizom_crm_mobile/core/navigation/section_reselect.dart';
import 'package:nizom_crm_mobile/core/network/api_exception.dart';
import 'package:nizom_crm_mobile/core/network/api_exception_l10n.dart';
import 'package:nizom_crm_mobile/core/network/get_retry_interceptor.dart';
import 'package:nizom_crm_mobile/core/utils/format.dart';
import 'package:nizom_crm_mobile/features/auth/presentation/auth_error_message.dart';
import 'package:nizom_crm_mobile/features/desk/domain/cash_day.dart';
import 'package:nizom_crm_mobile/features/desk/presentation/widgets/desk_cash_card.dart';
import 'package:nizom_crm_mobile/features/desk/presentation/widgets/desk_cash_plate.dart';
import 'package:nizom_crm_mobile/features/desk/presentation/widgets/desk_unmarked_block.dart';
import 'package:nizom_crm_mobile/features/home/domain/mentor_day_lessons.dart';
import 'package:nizom_crm_mobile/features/notifications/domain/unread_notifications.dart';
import 'package:nizom_crm_mobile/features/notifications/presentation/providers/notifications_provider.dart';
import 'package:nizom_crm_mobile/features/subscription/domain/subscription_status.dart';
import 'package:nizom_crm_mobile/features/subscription/presentation/providers/subscription_status_provider.dart';
import 'package:nizom_crm_mobile/features/subscription/presentation/widgets/subscription_alert.dart';
import 'package:nizom_crm_mobile/l10n/app_localizations_ru.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_filter_bar.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_nav_bar.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_refresh.dart';
import 'package:nizom_crm_mobile/shared/widgets/async_block.dart';
import 'package:nizom_crm_mobile/shared/widgets/edge_pressable.dart';
import 'package:nizom_crm_mobile/shared/widgets/filter_option_chip.dart';
import 'package:nizom_crm_mobile/shared/widgets/section_scroll_host.dart';
import 'package:nizom_crm_mobile/shared/widgets/status_badge.dart';

import '../support/fake_http_adapter.dart';
import '../support/routed_app.dart';
import '../support/test_app.dart';

final _l10n = AppLocalizationsRu();

void main() {
  group('Flagship DeskCashCard tactile craft', () {
    testWidgets(
      'Manager view renders tactile EdgePressable, Net hero, delta badge and 2 inset plates without overflow at 360px 1.3x',
      (tester) async {
        await tester.binding.setSurfaceSize(const Size(360, 700));
        addTearDown(() => tester.binding.setSurfaceSize(null));
        const cash = CashToday(
          today: CashDay(income: 6200, expense: 1350, netBalance: 4850),
          yesterday: CashDay(income: 4000, expense: 350, netBalance: 3650),
        );
        final opened = await pumpRoutedApp(
          tester,
          const MediaQuery(
            data: MediaQueryData(textScaler: TextScaler.linear(1.3)),
            child: SingleChildScrollView(child: DeskCashCard(cash: cash)),
          ),
        );

        expect(find.byType(EdgePressable), findsOneWidget);
        expect(find.byType(DeskCashPlate), findsNWidgets(2));
        expect(find.byType(StatusBadge), findsOneWidget);
        expect(find.textContaining('+1\u00A0200'), findsOneWidget);
        expect(find.text(_l10n.deskCashNet), findsOneWidget);
        expect(tester.takeException(), isNull);

        await tester.tap(find.byType(DeskCashCard));
        await tester.pumpAndSettle();
        expect(opened.single.location, '/finance/day');
      },
    );

    testWidgets('Admin view hides Net hero and delta badge', (tester) async {
      const cash = CashToday(
        today: CashDay(income: 2000, expense: 500),
        yesterday: CashDay(income: 1000),
      );
      await pumpApp(tester, const DeskCashCard(cash: cash));
      expect(find.text(_l10n.deskCashNet), findsNothing);
      expect(find.byType(StatusBadge), findsNothing);
      expect(find.byType(DeskCashPlate), findsNWidgets(2));
    });
  });

  group('DeskUnmarkedBlock preview cap & exact lesson deep-link', () {
    testWidgets(
      'caps Home preview to 3 rows, shows All button even for 5 lessons, and passes lessonId + date',
      (tester) async {
        final lessons = [
          for (var i = 1; i <= 5; i++)
            UnmarkedLesson(
              lessonId: 100 + i,
              groupId: 10 + i,
              groupName: 'Группа $i',
              lessonDate: DateTime(2026, 12, i),
              mentorName: 'Ментор $i',
            ),
        ];
        final opened = await pumpRoutedApp(
          tester,
          SingleChildScrollView(
            child: DeskUnmarkedBlock(
              unmarked: UnmarkedLessons(lessons: lessons, total: 5),
            ),
          ),
        );

        expect(find.text('Группа 1'), findsOneWidget);
        expect(find.text('Группа 3'), findsOneWidget);
        expect(find.text('Группа 4'), findsNothing);
        expect(find.text(_l10n.unmarkedAll(5)), findsOneWidget);

        await tester.tap(find.text('Группа 1'));
        await tester.pumpAndSettle();
        expect(
          opened.single.location,
          '/groups/11/journal?lessonId=101&date=2026-12-01',
        );
      },
    );
  });

  group('Network timeout, GET retry & text sanitization', () {
    test(
      'ApiException and authErrorMessage map Dio timeouts to errorTimeout',
      () {
        final ex = ApiException.fromDio(
          DioException(
            requestOptions: RequestOptions(path: '/test'),
            type: DioExceptionType.receiveTimeout,
          ),
        );
        expect(ex.kind, ApiErrorKind.timeout);
        expect(ex.isAnswerLost, isTrue);
        expect(ex.message(_l10n), _l10n.errorTimeout);
        expect(
          authErrorMessage(_l10n, ex, AuthErrorScope.login),
          _l10n.errorTimeout,
        );
      },
    );

    test(
      'GetRetryInterceptor retries transient GET once and never retries POST',
      () async {
        var getCalls = 0;
        var postCalls = 0;
        final adapter = FakeHttpAdapter((options) async {
          if (options.method == 'GET') {
            getCalls++;
            if (getCalls == 1) {
              throw DioException(
                requestOptions: options,
                type: DioExceptionType.receiveTimeout,
              );
            }
            return jsonBody({'ok': true});
          }
          postCalls++;
          throw DioException(
            requestOptions: options,
            type: DioExceptionType.receiveTimeout,
          );
        });
        final dio = fakeDio(adapter);
        dio.interceptors.add(
          GetRetryInterceptor(dio: dio, delay: Duration.zero),
        );

        final res = await dio.get<Object?>('/ping');
        expect(res.statusCode, 200);
        expect(getCalls, 2);

        await expectLater(
          dio.post<Object?>('/pay'),
          throwsA(isA<DioException>()),
        );
        expect(postCalls, 1);
      },
    );

    test('sanitizeBackendText converts abbreviated сом and formatCompactAmount rounds cleanly', () {
      expect(
        sanitizeBackendText('Оплата 500 сом прошла'),
        'Оплата 500\u00A0TJS прошла',
      );
      expect(sanitizeBackendText('Без сомнения'), 'Без сомнения');
      expect(formatCompactAmount(10001), '10k');
      expect(formatCompactAmount(150000), '150k');
      expect(formatCompactAmount(999999), '1M');
      expect(formatCompactAmount(1500000), '1,5M');
    });

    test(
      'unreadNotificationsCountProvider returns none when signed out',
      () async {
        final container = ProviderContainer();
        addTearDown(container.dispose);
        final count = await container.read(
          unreadNotificationsCountProvider.future,
        );
        expect(count, UnreadNotifications.none);
      },
    );
  });

  group('Shared UI Kit & Subscription fixes', () {
    testWidgets('AppFilterBar puts Reset chip first when active', (
      tester,
    ) async {
      await pumpApp(
        tester,
        AppFilterBar(
          onReset: () {},
          chips: [
            FilterOptionChip<int>(
              title: 'Курс',
              value: 1,
              clearable: false,
              options: const [FilterOption(value: 1, label: 'Python')],
              onChanged: (_) {},
            ),
          ],
        ),
      );
      final resetX = tester.getTopLeft(find.text(_l10n.filterReset)).dx;
      final chipX = tester.getTopLeft(find.text('Python')).dx;
      expect(resetX, lessThan(chipX));
    });

    testWidgets('AppButton.small top edge inside 44dp area registers tap', (
      tester,
    ) async {
      var taps = 0;
      await pumpApp(
        tester,
        Center(
          child: AppButton(
            label: 'Нажать',
            size: AppButtonSize.small,
            expanded: false,
            onPressed: () => taps++,
          ),
        ),
      );
      final rect = tester.getRect(find.byType(AppButton));
      expect(rect.height, greaterThanOrEqualTo(44));
      await tester.tapAt(Offset(rect.center.dx, rect.top + 1));
      await tester.pumpAndSettle();
      expect(taps, 1);
    });

    testWidgets('AsyncBlock surfaces localized ApiException timeout message', (
      tester,
    ) async {
      await pumpApp(
        tester,
        const AsyncBlock<String>(
          value: AsyncError<String>(
            ApiException(kind: ApiErrorKind.timeout),
            StackTrace.empty,
          ),
          loading: SizedBox(),
          data: Text.new,
        ),
      );
      expect(find.text(_l10n.errorTimeout), findsOneWidget);
    });

    testWidgets(
      'SectionScrollHost scrolls list back to top on active-tab reselect',
      (tester) async {
        late WidgetRef capturedRef;
        late ScrollController capturedController;
        await pumpApp(
          tester,
          Consumer(
            builder: (context, ref, _) {
              capturedRef = ref;
              return SectionScrollHost(
                path: AppRoutes.home,
                builder: (_, controller) {
                  capturedController = controller;
                  return ListView.builder(
                    controller: controller,
                    itemCount: 40,
                    itemBuilder: (_, i) =>
                        SizedBox(height: 60, child: Text('Row $i')),
                  );
                },
              );
            },
          ),
        );
        capturedController.jumpTo(400);
        expect(capturedController.offset, 400);
        capturedRef
            .read(sectionReselectProvider.notifier)
            .trigger(AppRoutes.home);
        await tester.pumpAndSettle();
        expect(capturedController.offset, 0);
      },
    );

    testWidgets('AppRefresh catches thrown error without crashing', (
      tester,
    ) async {
      await pumpApp(
        tester,
        AppRefresh(
          onRefresh: () async => throw Exception('boom'),
          child: ListView(
            children: const [SizedBox(height: 600, child: Text('Top'))],
          ),
        ),
      );
      await tester.drag(find.text('Top'), const Offset(0, 300));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });

    testWidgets('AppNavBar reserves topClearance above its border', (
      tester,
    ) async {
      await pumpApp(
        tester,
        AppNavBar(
          selectedIndex: 0,
          onSelected: (_) {},
          items: const [
            AppNavItem(
              icon: LucideIcons.house,
              selectedIcon: LucideIcons.house,
              label: 'Главная',
            ),
            AppNavItem(
              icon: LucideIcons.user,
              selectedIcon: LucideIcons.user,
              label: 'Профиль',
            ),
          ],
        ),
      );
      final bar = tester.getSize(find.byType(AppNavBar));
      expect(
        bar.height,
        greaterThanOrEqualTo(AppNavBar.height + AppNavBar.topClearance),
      );
    });

    testWidgets('SubscriptionAlert warns when student limit is reached', (
      tester,
    ) async {
      await pumpApp(
        tester,
        const SubscriptionAlert(),
        overrides: [
          subscriptionStatusProvider.overrideWith(
            (ref) async => const SubscriptionStatus(
              studentCapacity: 100,
              studentsUsed: 100,
              smsBalance: 500,
            ),
          ),
        ],
      );
      expect(
        find.text(_l10n.subscriptionAlertStudentLimit(100, 100)),
        findsOneWidget,
      );
    });
  });
}
