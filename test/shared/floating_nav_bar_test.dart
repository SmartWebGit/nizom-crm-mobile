import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nizom_crm_mobile/core/theme/app_theme.dart';
import 'package:nizom_crm_mobile/shared/widgets/floating_nav_bar.dart';

void main() {
  testWidgets(
    'FloatingNavBar has compact height and does not stretch vertically in Scaffold',
    (tester) async {
      var selected = 0;

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: Scaffold(
            extendBody: true,
            body: const Center(child: Text('Body')),
            bottomNavigationBar: FloatingNavBar(
              selectedIndex: selected,
              onSelected: (i) => selected = i,
              items: const [
                FloatingNavItem(
                  icon: Icons.home_outlined,
                  selectedIcon: Icons.home,
                  label: 'Главная',
                ),
                FloatingNavItem(
                  icon: Icons.groups_outlined,
                  selectedIcon: Icons.groups,
                  label: 'Группы',
                ),
                FloatingNavItem(
                  icon: Icons.person_outline,
                  selectedIcon: Icons.person,
                  label: 'Профиль',
                ),
              ],
            ),
          ),
        ),
      );

      final navBarFinder = find.byType(FloatingNavBar);
      expect(navBarFinder, findsOneWidget);

      final size = tester.getSize(navBarFinder);
      // The bar must be compact (around 70-90px), never stretching to full screen height (e.g. 600px).
      expect(size.height, lessThan(120));
      expect(size.height, greaterThan(50));

      // Tap on second item
      await tester.tap(find.text('Группы'));
      await tester.pumpAndSettle();
      expect(selected, 1);
    },
  );
}
