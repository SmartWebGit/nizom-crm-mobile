import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/core/theme/app_theme.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_card.dart';
import 'package:nizom_crm_mobile/shared/widgets/edge_pressable.dart';
import 'package:nizom_crm_mobile/shared/widgets/empty_state.dart';
import 'package:nizom_crm_mobile/shared/widgets/filter_option_chip.dart';
import 'package:nizom_crm_mobile/shared/widgets/search_field.dart';
import 'package:nizom_crm_mobile/shared/widgets/skeleton.dart';

/// Things that used to be invisible: grey on the grey screen, or a block of zero size.
Future<void> _pump(WidgetTester tester, Widget child) => tester.pumpWidget(
  MaterialApp(
    theme: AppTheme.light,
    locale: AppLocales.ru,
    supportedLocales: AppLocales.supported,
    localizationsDelegates: AppLocales.delegates,
    home: Scaffold(
      body: Center(child: SizedBox(width: 300, child: child)),
    ),
  ),
);

void main() {
  final screen = AppTheme.light.scaffoldBackgroundColor;

  testWidgets('the search field has its own face and a border', (tester) async {
    await _pump(tester, SearchField(hint: 'Search', onChanged: (_) {}));

    final decoration = tester
        .widget<InputDecorator>(find.byType(InputDecorator))
        .decoration;
    expect(decoration.filled, isTrue);
    expect(
      WidgetStateProperty.resolveAs<Color?>(decoration.fillColor, {}),
      isNot(screen),
    );
    expect(decoration.enabledBorder!.borderSide.style, BorderStyle.solid);
  });

  testWidgets('a filter chip is not the color of the screen', (tester) async {
    await _pump(
      tester,
      FilterOptionChip<int>(
        title: 'Course',
        value: null,
        options: const [],
        onChanged: (_) {},
      ),
    );

    final key = tester.widget<EdgePressable>(
      find.descendant(
        of: find.byType(FilterOptionChip<int>),
        matching: find.byType(EdgePressable),
      ),
    );
    expect(key.face, AppColors.light.card);
    expect(key.face, isNot(screen));
  });

  testWidgets('an empty state sits on a card', (tester) async {
    await _pump(tester, const EmptyState(message: 'Nothing'));

    expect(find.byType(AppCard), findsOneWidget);
    expect(tester.getSize(find.byType(AppCard)).width, 300);
  });

  testWidgets('on a white surface the empty state has no second card', (
    tester,
  ) async {
    await _pump(tester, const EmptyState(message: 'Nothing', framed: false));

    expect(find.byType(AppCard), findsNothing);
    expect(find.text('Nothing'), findsOneWidget);
  });

  testWidgets('a skeleton block without a width fills a centred column', (
    tester,
  ) async {
    await _pump(tester, const Column(children: [SkeletonBox(height: 48)]));

    expect(tester.getSize(find.byType(SkeletonBox)), const Size(300, 48));
  });

  testWidgets('in a row such a block takes no width and does not throw', (
    tester,
  ) async {
    await _pump(tester, const Row(children: [SkeletonBox(height: 48)]));

    expect(tester.takeException(), isNull);
    expect(tester.getSize(find.byType(SkeletonBox)).width, 0);
  });
}
