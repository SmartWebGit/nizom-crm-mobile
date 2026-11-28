import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:nizom_crm_mobile/core/auth/auth_controller.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/navigation/app_modules.dart';
import 'package:nizom_crm_mobile/core/navigation/leave_guards.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/providers/journal_outbox_provider.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_nav_bar.dart';

/// Frame of every signed-in screen: the body plus the bottom bar with the modules this role sees.
/// Inner screens (a group, its journal) are inside it too and keep the section the person came from
/// lit.
class AppShell extends ConsumerStatefulWidget {
  const AppShell({super.key, required this.location, required this.child});

  final String location;
  final Widget child;

  @override
  ConsumerState<AppShell> createState() => _AppShellState();
}

class _AppShellState extends ConsumerState<AppShell> {
  /// The last section start that was on screen ('/', '/groups'...).
  String? _sectionStart;

  @override
  void initState() {
    super.initState();
    _remember();
  }

  @override
  void didUpdateWidget(AppShell oldWidget) {
    super.didUpdateWidget(oldWidget);
    _remember();
  }

  void _remember() {
    if (appModules.any((module) => module.path == widget.location)) {
      _sectionStart = widget.location;
    }
  }

  int _selectedIndex(List<AppModule> modules) {
    // The section the person came from: a journal opened from "Today" keeps "Today" lit.
    final cameFrom = modules.indexWhere(
      (module) => module.path == _sectionStart,
    );
    if (cameFrom >= 0) return cameFrom;

    // Opened without passing a section first: the longest matching path wins, so '/' (home) does
    // not swallow '/groups'.
    var best = 0;
    var bestLength = -1;
    for (var i = 0; i < modules.length; i++) {
      final path = modules[i].path;
      final matches = path == '/'
          ? widget.location == '/'
          : widget.location.startsWith(path);
      if (matches && path.length > bestLength) {
        best = i;
        bestLength = path.length;
      }
    }
    return best;
  }

  /// Goes to the start of a section, unless a screen with unsaved work wants to stay.
  Future<void> _open(String path) async {
    final leave = await ref.read(leaveGuardsProvider).canLeave();
    if (leave && mounted) context.go(path);
  }

  @override
  Widget build(BuildContext context) {
    final role = ref.watch(currentRoleProvider);
    if (role == null) return Scaffold(body: widget.child);

    // The offline journal queue lives as long as the signed-in app: it sends by itself when the
    // network comes back.
    ref.watch(journalOutboxProvider);

    final modules = visibleModules(role);
    final l10n = context.l10n;
    final selected = _selectedIndex(modules);

    return Scaffold(
      body: SafeArea(bottom: false, child: widget.child),
      bottomNavigationBar: AppNavBar(
        selectedIndex: selected,
        onSelected: (index) => _open(modules[index].path),
        onReselected: () => _open(modules[selected].path),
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
