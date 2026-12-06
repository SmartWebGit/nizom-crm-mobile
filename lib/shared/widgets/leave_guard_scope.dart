import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/navigation/leave_guards.dart';
import 'package:nizom_crm_mobile/shared/widgets/section_pages.dart';

/// While it is on screen, switching the section of the bottom bar first calls [onLeaveRequested].
/// Pair it with `PopScope`, which covers the back button.
class LeaveGuardScope extends ConsumerStatefulWidget {
  const LeaveGuardScope({
    super.key,
    required this.onLeaveRequested,
    required this.child,
  });

  final LeaveGuard onLeaveRequested;
  final Widget child;

  @override
  ConsumerState<LeaveGuardScope> createState() => _LeaveGuardScopeState();
}

class _LeaveGuardScopeState extends ConsumerState<LeaveGuardScope> {
  /// Kept from `initState`: `ref` may not be used in `dispose`.
  late final LeaveGuards _guards;

  /// Reads the callback at call time, so it sees the latest state of the screen. A screen in a
  /// hidden section has nothing to lose by this switch and stays quiet: the same journal may be
  /// open there too, and the person must be asked once.
  Future<bool> _ask() async =>
      !SectionVisibility.of(context) || await widget.onLeaveRequested();

  @override
  void initState() {
    super.initState();
    _guards = ref.read(leaveGuardsProvider)..add(_ask);
  }

  @override
  void dispose() {
    _guards.remove(_ask);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
