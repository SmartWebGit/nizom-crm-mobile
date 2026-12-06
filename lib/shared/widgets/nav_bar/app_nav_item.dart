import 'package:material_ui/material_ui.dart';

/// One section of [AppNavBar].
class AppNavItem {
  const AppNavItem({
    required this.icon,
    required this.selectedIcon,
    required this.label,
    this.badge = 0,
  });

  final IconData icon;
  final IconData selectedIcon;
  final String label;

  /// Red counter on the tile of an inactive section (unmarked lessons).
  final int badge;
}
