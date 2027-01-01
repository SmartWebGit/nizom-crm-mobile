import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/theme/app_haptics.dart';

/// "Pull down to refresh" of a scrolling list or screen: the round indicator of the theme plus a
/// short tick when the user pulled far enough and let go. [child] must scroll (give a short list
/// `AlwaysScrollableScrollPhysics`). The old data stays on screen while [onRefresh] runs.
///
/// No sound on purpose: a list is refreshed often, a sound every time would tire.
class AppRefresh extends StatelessWidget {
  const AppRefresh({super.key, required this.onRefresh, required this.child});

  /// Loads the data again; the indicator spins until it completes.
  final Future<void> Function() onRefresh;
  final Widget child;

  Future<void> _refresh() async {
    unawaited(AppHaptics.tick());
    try {
      await onRefresh();
    } on Object {
      // Providers surface their own error state; pull-to-refresh must never crash unhandled.
    }
  }

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(onRefresh: _refresh, child: child);
  }
}
