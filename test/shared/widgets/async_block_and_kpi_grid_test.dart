import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nizom_crm_mobile/core/enums/gender.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/network/api_exception.dart';
import 'package:nizom_crm_mobile/core/theme/app_theme.dart';
import 'package:nizom_crm_mobile/l10n/app_localizations_ru.dart';
import 'package:nizom_crm_mobile/shared/widgets/async_block.dart';
import 'package:nizom_crm_mobile/shared/widgets/gender_badge.dart';
import 'package:nizom_crm_mobile/shared/widgets/kpi_grid.dart';
import 'package:nizom_crm_mobile/shared/widgets/metric_card.dart';
import 'package:nizom_crm_mobile/shared/widgets/skeleton.dart';

final _l10n = AppLocalizationsRu();

Widget _wrap(Widget child, {ThemeData? theme, bool disableAnimations = false}) {
  return MaterialApp(
    theme: theme ?? AppTheme.light,
    locale: AppLocales.ru,
    supportedLocales: AppLocales.supported,
    localizationsDelegates: AppLocales.delegates,
    home: MediaQuery(
      data: MediaQueryData(disableAnimations: disableAnimations),
      child: Scaffold(
        body: Padding(padding: const EdgeInsets.all(16), child: child),
      ),
    ),
  );
}

void main() {
  group('GenderBadge', () {
    testWidgets('shows male, female and muted fallback', (tester) async {
      await tester.pumpWidget(
        _wrap(
          const Column(
            children: [
              GenderBadge(gender: Gender.male),
              GenderBadge(gender: Gender.female),
              GenderBadge(gender: null),
            ],
          ),
        ),
      );

      expect(find.text(_l10n.genderMale), findsOneWidget);
      expect(find.byIcon(Icons.male), findsOneWidget);
      expect(find.text(_l10n.genderFemale), findsOneWidget);
      expect(find.byIcon(Icons.female), findsOneWidget);
      expect(find.text(_l10n.notSpecified), findsOneWidget);
    });
  });

  group('KpiGrid', () {
    testWidgets('renders 2 columns and spans an odd last tile full width', (
      tester,
    ) async {
      await tester.pumpWidget(
        _wrap(
          const SizedBox(
            width: 360,
            child: KpiGrid(
              children: [
                MetricCard(label: 'A', value: '1'),
                MetricCard(label: 'B', value: '2'),
                MetricCard(label: 'C', value: '3'),
              ],
            ),
          ),
        ),
      );

      final rectA = tester.getRect(find.widgetWithText(MetricCard, 'A'));
      final rectB = tester.getRect(find.widgetWithText(MetricCard, 'B'));
      final rectC = tester.getRect(find.widgetWithText(MetricCard, 'C'));

      expect(rectA.top, rectB.top);
      expect(rectC.top, greaterThan(rectA.bottom));
      expect(rectC.width, greaterThan(rectA.width));
    });
  });

  group('SkeletonGroup', () {
    testWidgets('drives SkeletonBox with one FadeTransition and semantics', (
      tester,
    ) async {
      await tester.pumpWidget(
        _wrap(
          const SkeletonGroup(
            child: Column(
              children: [SkeletonBox(height: 16), SkeletonBox(height: 24)],
            ),
          ),
        ),
      );

      expect(
        find.descendant(
          of: find.byType(SkeletonGroup),
          matching: find.byType(FadeTransition),
        ),
        findsOneWidget,
      );
      expect(find.bySemanticsLabel(_l10n.loadingLabel), findsOneWidget);
    });
  });

  group('AsyncBlock', () {
    testWidgets(
      'renders skeleton while loading and keeps stale data on refresh',
      (tester) async {
        await tester.pumpWidget(
          _wrap(
            AsyncBlock<String>(
              value: const AsyncValue.loading(),
              loading: const SkeletonBox(height: 40),
              data: (d) => Text(d),
            ),
          ),
        );

        expect(find.byType(SkeletonGroup), findsOneWidget);

        final refreshing = const AsyncLoading<String>().copyWithPrevious(
          const AsyncData('Existing content'),
        );
        await tester.pumpWidget(
          _wrap(
            AsyncBlock<String>(
              value: refreshing,
              loading: const SkeletonBox(height: 40),
              data: (d) => Text(d),
            ),
          ),
        );

        expect(find.text('Existing content'), findsOneWidget);
        expect(find.byType(SkeletonGroup), findsNothing);
      },
    );

    testWidgets(
      'fades content in after skeleton and respects disableAnimations',
      (tester) async {
        await tester.pumpWidget(
          _wrap(
            AsyncBlock<String>(
              key: const ValueKey('animated'),
              value: const AsyncValue.loading(),
              loading: const SkeletonBox(height: 40),
              data: (d) => Text(d),
            ),
          ),
        );
        expect(find.byType(SkeletonGroup), findsOneWidget);

        await tester.pumpWidget(
          _wrap(
            AsyncBlock<String>(
              key: const ValueKey('animated'),
              value: const AsyncValue.data('Loaded'),
              loading: const SkeletonBox(height: 40),
              data: (d) => Text(d),
            ),
          ),
        );

        expect(find.byType(SkeletonGroup), findsNothing);
        // The nearest fade is the block's own; the page route above adds fades of its own.
        final fade = tester.widget<FadeTransition>(
          find
              .ancestor(
                of: find.text('Loaded'),
                matching: find.byType(FadeTransition),
              )
              .first,
        );
        expect(fade.opacity.value, lessThan(1.0));
        await tester.pumpAndSettle();
        expect(fade.opacity.value, 1.0);

        await tester.pumpWidget(
          _wrap(
            AsyncBlock<String>(
              key: const ValueKey('disabled'),
              value: const AsyncValue.loading(),
              loading: const SkeletonBox(height: 40),
              data: (d) => Text(d),
            ),
            disableAnimations: true,
          ),
        );
        await tester.pumpWidget(
          _wrap(
            AsyncBlock<String>(
              key: const ValueKey('disabled'),
              value: const AsyncValue.data('Instant'),
              loading: const SkeletonBox(height: 40),
              data: (d) => Text(d),
            ),
            disableAnimations: true,
          ),
        );
        final instantFade = tester.widget<FadeTransition>(
          find
              .ancestor(
                of: find.text('Instant'),
                matching: find.byType(FadeTransition),
              )
              .first,
        );
        expect(instantFade.opacity.value, 1.0);
      },
    );

    testWidgets('shows BlockErrorCard with retry and hides on 403', (
      tester,
    ) async {
      var retried = 0;
      await tester.pumpWidget(
        _wrap(
          AsyncBlock<String>(
            value: AsyncValue.error(
              const ApiException(kind: ApiErrorKind.noConnection),
              StackTrace.empty,
            ),
            loading: const SkeletonBox(height: 40),
            onRetry: () => retried++,
            data: (d) => Text(d),
          ),
        ),
      );

      expect(find.text(_l10n.blockLoadError), findsOneWidget);
      await tester.tap(find.text(_l10n.retry));
      expect(retried, 1);

      await tester.pumpWidget(
        _wrap(
          AsyncBlock<String>(
            value: AsyncValue.error(
              const ApiException(kind: ApiErrorKind.forbidden, statusCode: 403),
              StackTrace.empty,
            ),
            loading: const SkeletonBox(height: 40),
            onRetry: () => retried++,
            data: (d) => Text(d),
          ),
        ),
      );

      expect(find.text(_l10n.blockLoadError), findsNothing);
    });

    testWidgets(
      'hides empty secondary block and shows empty card for primary',
      (tester) async {
        await tester.pumpWidget(
          _wrap(
            AsyncBlock<List<int>>(
              value: const AsyncValue.data([]),
              loading: const SkeletonBox(height: 40),
              isEmpty: (list) => list.isEmpty,
              isSecondary: true,
              emptyMessage: 'No items',
              data: (list) => Text('${list.length}'),
            ),
          ),
        );

        expect(find.text('No items'), findsNothing);

        await tester.pumpWidget(
          _wrap(
            AsyncBlock<List<int>>(
              value: const AsyncValue.data([]),
              loading: const SkeletonBox(height: 40),
              isEmpty: (list) => list.isEmpty,
              isSecondary: false,
              emptyMessage: 'No items',
              data: (list) => Text('${list.length}'),
            ),
          ),
        );

        expect(find.text('No items'), findsOneWidget);
      },
    );
  });
}
