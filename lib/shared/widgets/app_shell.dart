import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:nizom_crm_mobile/core/auth/auth_controller.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/navigation/app_modules.dart';
import 'package:nizom_crm_mobile/core/navigation/leave_guards.dart';
import 'package:nizom_crm_mobile/core/navigation/section_refresh.dart';
import 'package:nizom_crm_mobile/core/navigation/tab_direction.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/providers/journal_outbox_provider.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_nav_bar.dart';
import 'package:nizom_crm_mobile/shared/widgets/section_swipe.dart';

/// Frame of every signed-in screen: the body plus the bottom bar with the modules this role sees.
/// Inner screens (a group, its journal) are inside it too. Each section keeps its own screens, so
/// a journal opened from "Today" belongs to "Today" and keeps it lit. A tap on another section
/// shows it as it was left; a tap on the active one goes back to its start. On the start screen of
/// a section a horizontal swipe anywhere moves to the neighbouring section ([SectionSwipe]); on
/// inner screens it does not, there the swipe means "back".
class AppShell extends ConsumerStatefulWidget {
  const AppShell({super.key, required this.location, required this.shell});

  final String location;

  /// The sections and which one is on screen.
  final StatefulNavigationShell shell;

  @override
  ConsumerState<AppShell> createState() => _AppShellState();
}

class _AppShellState extends ConsumerState<AppShell> {
  /// How far a swipe on the screen has pulled the neighbouring section; the bar follows it.
  final _dragProgress = ValueNotifier<double>(0);

  @override
  void dispose() {
    _dragProgress.dispose();
    super.dispose();
  }

  /// The start path of the branch at [index] ('/', '/groups'...).
  String? _branchPath(int index) =>
      widget.shell.route.branches[index].defaultRoute?.path;

  int _selectedIndex(List<AppModule> modules) {
    final path = _branchPath(widget.shell.currentIndex);
    final index = modules.indexWhere((module) => module.path == path);
    return index < 0 ? 0 : index;
  }

  /// Opens section [index] (coming from [from]) as it was left, or at its start when it is already
  /// on screen, unless a screen with unsaved work wants to stay.
  Future<void> _open(List<AppModule> modules, int from, int index) async {
    final leave = await ref.read(leaveGuardsProvider).canLeave();
    if (!leave || !mounted) return;
    TabDirection.between(from, index);
    final path = modules[index].path;
    final branch = Iterable<int>.generate(widget.shell.route.branches.length)
        .firstWhere((i) => _branchPath(i) == path);
    refreshSection(ref, path);
    widget.shell.goBranch(branch, initialLocation: index == from);
  }

  @override
  Widget build(BuildContext context) {
    final role = ref.watch(currentRoleProvider);
    if (role == null) return Scaffold(body: widget.shell);

    // The offline journal queue lives as long as the signed-in app: it sends by itself when the
    // network comes back.
    ref.watch(journalOutboxProvider);

    final modules = visibleModules(role);
    final l10n = context.l10n;
    final selected = _selectedIndex(modules);
    final onSectionStart = modules.any(
      (module) => module.path == widget.location,
    );

    return Scaffold(
      body: SectionSwipe(
        enabled: onSectionStart,
        hasPrevious: selected > 0,
        hasNext: selected < modules.length - 1,
        progress: _dragProgress,
        onPrevious: () => _open(modules, selected, selected - 1),
        onNext: () => _open(modules, selected, selected + 1),
        child: SafeArea(bottom: false, child: widget.shell),
      ),
      bottomNavigationBar: AppNavBar(
        selectedIndex: selected,
        dragProgress: _dragProgress,
        onSelected: (index) => _open(modules, selected, index),
        onReselected: () => _open(modules, selected, selected),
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
