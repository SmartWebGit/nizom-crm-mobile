import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:nizom_crm_mobile/core/auth/auth_controller.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/navigation/app_modules.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/providers/journal_outbox_provider.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_nav_bar.dart';

/// Frame of every signed-in screen: the body plus the bottom bar with the modules this role sees.
class AppShell extends ConsumerWidget {
  const AppShell({super.key, required this.location, required this.child});

  final String location;
  final Widget child;

  int _selectedIndex(List<AppModule> modules) {
    // The longest matching path wins, so '/' (home) does not swallow '/groups'.
    var best = 0;
    var bestLength = -1;
    for (var i = 0; i < modules.length; i++) {
      final path = modules[i].path;
      final matches = path == '/' ? location == '/' : location.startsWith(path);
      if (matches && path.length > bestLength) {
        best = i;
        bestLength = path.length;
      }
    }
    return best;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final role = ref.watch(currentRoleProvider);
    if (role == null) return Scaffold(body: child);

    // The offline journal queue lives as long as the signed-in app: it sends by itself when the
    // network comes back.
    ref.watch(journalOutboxProvider);

    final modules = visibleModules(role);
    final l10n = context.l10n;

    return Scaffold(
      body: SafeArea(bottom: false, child: child),
      bottomNavigationBar: AppNavBar(
        selectedIndex: _selectedIndex(modules),
        onSelected: (index) => context.go(modules[index].path),
        items: [
          for (final module in modules)
            AppNavItem(
              icon: module.icon,
              selectedIcon: module.selectedIcon,
              label: module.label(l10n),
            ),
        ],
      ),
    );
  }
}
