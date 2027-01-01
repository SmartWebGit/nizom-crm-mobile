import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/app/return_refresh.dart';
import 'package:nizom_crm_mobile/app/section_refresh.dart';
import 'package:nizom_crm_mobile/core/auth/auth_controller.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/navigation/app_modules.dart';
import 'package:nizom_crm_mobile/core/navigation/leave_guards.dart';
import 'package:nizom_crm_mobile/core/network/connectivity_provider.dart';
import 'package:nizom_crm_mobile/core/network/network_gate_provider.dart';
import 'package:nizom_crm_mobile/core/sound/app_sound.dart';
import 'package:nizom_crm_mobile/core/sound/app_sounds.dart';
import 'package:nizom_crm_mobile/core/theme/app_motion.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/providers/journal_outbox_provider.dart';
import 'package:nizom_crm_mobile/features/notifications/presentation/providers/notifications_provider.dart';
import 'package:nizom_crm_mobile/features/notifications/presentation/widgets/push_permission_sheet.dart';
import 'package:nizom_crm_mobile/features/subscription/presentation/providers/subscription_status_provider.dart';
import 'package:nizom_crm_mobile/features/unmarked/presentation/providers/unmarked_providers.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_nav_bar.dart';
import 'package:nizom_crm_mobile/shared/widgets/section_drag.dart';
import 'package:nizom_crm_mobile/shared/widgets/section_pages.dart';
import 'package:nizom_crm_mobile/shared/widgets/section_position.dart';

/// Frame of every signed-in screen: the body plus the bottom bar with the modules this role sees.
/// Inner screens (a group, its journal) are inside it too. Each section keeps its own screens, so
/// a journal opened from "Today" belongs to "Today" and keeps it lit. A tap on another section
/// shows it as it was left; a tap on the active one goes back to its start. On the start screen of
/// a section a horizontal swipe anywhere drags the neighbouring one in ([SectionDrag]); on inner
/// screens it does not, there the swipe means "back".
class AppShell extends ConsumerStatefulWidget {
  const AppShell({super.key, required this.location, required this.shell});

  final String location;

  /// The sections and which one is on screen.
  final StatefulNavigationShell shell;

  @override
  ConsumerState<AppShell> createState() => _AppShellState();
}

class _AppShellState extends ConsumerState<AppShell>
    with SingleTickerProviderStateMixin {
  late final SectionPosition _position;

  /// Branches opened so far: their data is refreshed when they are opened again.
  final _opened = <int>{};

  /// The section to refresh once the movement ends.
  String? _toRefresh;

  /// Coming back to the app asks again for what the frame itself shows, and after a while for
  /// what is on screen.
  late final AppLifecycleListener _lifecycle;
  final _returnRefresh = ReturnRefresh();

  @override
  void initState() {
    super.initState();
    final role = ref.read(currentRoleProvider);
    _position = SectionPosition(
      vsync: this,
      initial: role == null ? 0 : _selectedIndex(visibleModules(role)),
      onStill: _refreshOpened,
    );
    _opened.add(widget.shell.currentIndex);
    _lifecycle = AppLifecycleListener(
      onHide: _returnRefresh.left,
      onResume: _onResume,
    );
    // Signed in: once per sign-in, explain why the app wants to send notifications.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) PushPermissionSheet.showIfNeeded(context, ref);
    });
  }

  void _onResume() {
    // While blocked, OfflineBackGuard re-checks the connection on resume.
    if (ref.read(networkGateProvider).isBlocked) return;
    _refreshAfterReconnect(staleOnly: true);
  }

  void _refreshAfterReconnect({required bool staleOnly}) {
    ref
      ..invalidate(subscriptionStatusProvider)
      ..invalidate(unmarkedCountProvider)
      ..invalidate(unreadNotificationsCountProvider);
    // The network may be back without the phone having said so.
    unawaited(ref.read(journalOutboxProvider.notifier).flush());
    final online = ref.read(isOnlineProvider).value ?? true;
    // Always consumed, so an old "left" time cannot cause a second refresh later.
    final stale = _returnRefresh.takeStale(online: online);
    if (!staleOnly || stale) {
      refreshOnReturn(ref, _branchPath(widget.shell.currentIndex));
    }
  }

  @override
  void didUpdateWidget(AppShell oldWidget) {
    super.didUpdateWidget(oldWidget);
    _opened.add(widget.shell.currentIndex);
    // The section was changed past the bar (a link on the home screen): the screens follow.
    final role = ref.read(currentRoleProvider);
    if (role == null ||
        oldWidget.shell.currentIndex == widget.shell.currentIndex) {
      return;
    }
    // After the frame: moving rebuilds the bar, which is not allowed while building.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final selected = _selectedIndex(visibleModules(role));
      if (selected == _position.target) return;
      _position.glideTo(selected, instant: AppMotion.reduced(context));
    });
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    _position.dispose();
    super.dispose();
  }

  void _refreshOpened() {
    final path = _toRefresh;
    _toRefresh = null;
    if (path != null && mounted) refreshSection(ref, path);
  }

  /// The start path of the branch at [index] ('/', '/groups'...).
  String? _branchPath(int index) =>
      widget.shell.route.branches[index].defaultRoute?.path;

  int _selectedIndex(List<AppModule> modules) {
    final path = _branchPath(widget.shell.currentIndex);
    final index = modules.indexWhere((module) => module.path == path);
    return index < 0 ? 0 : index;
  }

  int _branchOf(AppModule module) =>
      Iterable<int>.generate(widget.shell.route.branches.length)
          .firstWhere((i) => _branchPath(i) == module.path);

  /// Opens section [index] (coming from [from]) as it was left, or at its start when it is already
  /// on screen, unless a screen with unsaved work wants to stay. [velocity] is that of the finger.
  Future<void> _open(
    List<AppModule> modules,
    int from,
    int index, {
    double? velocity,
  }) async {
    final leave = await ref.read(leaveGuardsProvider).canLeave();
    if (!mounted) return;
    final instant = AppMotion.reduced(context);
    if (!leave) return _position.glideTo(from, instant: instant);

    final branch = _branchOf(modules[index]);
    if (index != from) AppSounds.play(AppSound.tap);
    // The first time a section loads its data by itself. Later it is refreshed once it stands
    // still: new data must not disturb the movement.
    _toRefresh = _opened.contains(branch) ? modules[index].path : null;
    _position.glideTo(index, velocity: velocity, instant: instant);
    final onStart = modules.any((module) => module.path == widget.location);
    if (index == from && onStart) {
      final scroll = PrimaryScrollController.maybeOf(context);
      if (scroll != null && scroll.hasClients && scroll.offset > 0) {
        unawaited(
          scroll.animateTo(
            0,
            duration: AppMotion.resolve(context, AppMotion.base),
            curve: AppMotion.curve,
          ),
        );
      }
    }
    widget.shell.goBranch(branch, initialLocation: index == from);
  }

  @override
  Widget build(BuildContext context) {
    final role = ref.watch(currentRoleProvider);
    if (role == null) return Scaffold(body: widget.shell);

    // The offline journal queue lives as long as the signed-in app: it sends by itself when the
    // network comes back.
    ref
      ..watch(journalOutboxProvider)
      ..listen<NetworkGateState>(networkGateProvider, (previous, next) {
        if ((previous?.isBlocked ?? false) && !next.isBlocked) {
          _refreshAfterReconnect(staleOnly: false);
        }
      });
    // Keeps the subscription's read-only mode right on every screen.
    ref.watch(subscriptionStatusProvider);
    final unmarked = ref.watch(unmarkedCountProvider).value ?? 0;

    final modules = visibleModules(role);
    final l10n = context.l10n;
    final selected = _selectedIndex(modules);
    final onSectionStart = modules.any(
      (module) => module.path == widget.location,
    );

    return PopScope(
      // Android Back on a non-Home root tab returns to Home instead of exiting immediately.
      canPop: !onSectionStart || selected == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && onSectionStart && selected != 0) {
          _open(modules, selected, 0);
        }
      },
      child: Scaffold(
        body: SectionDrag(
          position: _position,
          enabled: onSectionStart,
          selected: selected,
          count: modules.length,
          onOpen: (index, velocity) =>
              _open(modules, selected, index, velocity: velocity),
          child: SafeArea(
            bottom: false,
            child: SectionScope(
              position: _position,
              order: [for (final module in modules) _branchOf(module)],
              child: widget.shell,
            ),
          ),
        ),
        bottomNavigationBar: AppNavBar(
          selectedIndex: selected,
          position: _position.animation,
          playSound: false,
          onSelected: (index) => _open(modules, selected, index),
          onReselected: () => _open(modules, selected, selected),
          items: [
            for (final module in modules)
              AppNavItem(
                icon: module.icon,
                selectedIcon: module.selectedIcon,
                label: module.label(l10n),
                badge: module.path == AppRoutes.more ? unmarked : 0,
              ),
          ],
        ),
      ),
    );
  }
}
