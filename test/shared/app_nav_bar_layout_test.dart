import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_theme.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_nav_bar.dart';

import '../support/app_fonts.dart';

/// The mentor's bar on a small phone (360 wide).
class _Bar extends StatelessWidget {
  const _Bar({required this.selected, required this.scale});

  final int selected;
  final double scale;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return MediaQuery(
      data: MediaQuery.of(context)
          .copyWith(textScaler: TextScaler.linear(scale)),
      child: Scaffold(
        bottomNavigationBar: AppNavBar(
          selectedIndex: selected,
          onSelected: (_) {},
          items: [
            for (final label in [
              l10n.navToday,
              l10n.navGroups,
              l10n.navClusters,
              l10n.navSalary,
              l10n.navProfile,
            ])
              AppNavItem(
                icon: LucideIcons.calendarDays,
                selectedIcon: LucideIcons.calendarDays,
                label: label,
                badge: 2,
              ),
          ],
        ),
      ),
    );
  }
}

Future<void> _pump(
  WidgetTester tester,
  Locale locale,
  double scale,
  int selected,
) => tester.pumpWidget(
  MaterialApp(
    theme: AppTheme.light,
    locale: locale,
    supportedLocales: AppLocales.supported,
    localizationsDelegates: AppLocales.delegates,
    home: _Bar(selected: selected, scale: scale),
  ),
);

void main() {
  // The test font hides what the real one does to the line height.
  setUpAll(loadAppFonts);

  for (final locale in AppLocales.supported) {
    for (final scale in [1.0, 1.15, 1.3, 2.0]) {
      testWidgets('$locale ×$scale: nothing overflows at rest or on the way', (
        tester,
      ) async {
        tester.view
          ..devicePixelRatio = 2.75
          ..physicalSize = const Size(360 * 2.75, 800 * 2.75);
        addTearDown(tester.view.reset);

        await _pump(tester, locale, scale, 0);
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull, reason: 'at rest');

        for (final next in [1, 4, 2, 3, 0]) {
          await _pump(tester, locale, scale, next);
          for (var frame = 0; frame < 40; frame++) {
            await tester.pump(const Duration(milliseconds: 8));
            expect(
              tester.takeException(),
              isNull,
              reason: 'to $next, frame $frame',
            );
          }
        }
      });

      testWidgets('$locale ×$scale: no name is cut', (tester) async {
        tester.view
          ..devicePixelRatio = 2.75
          ..physicalSize = const Size(360 * 2.75, 800 * 2.75);
        addTearDown(tester.view.reset);

        for (var selected = 0; selected < 5; selected++) {
          await _pump(tester, locale, scale, selected);
          await tester.pumpAndSettle();
          final bar = tester.widget<AppNavBar>(find.byType(AppNavBar));
          final name = bar.items[selected].label;
          expect(
            tester
                .renderObject<RenderParagraph>(find.text(name))
                .didExceedMaxLines,
            isFalse,
            reason: name,
          );
        }
      });
    }
  }
}
