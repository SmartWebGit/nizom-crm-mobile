import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/navigation/section_reselect.dart';
import 'package:nizom_crm_mobile/core/theme/app_motion.dart';

/// Owns a [ScrollController] for a shell root screen and scrolls it smoothly back to `0` whenever
/// the user re-taps that section's active bottom-bar tab ([sectionReselectProvider]).
class SectionScrollHost extends ConsumerStatefulWidget {
  const SectionScrollHost({
    super.key,
    required this.path,
    required this.builder,
  });

  final String path;
  final Widget Function(BuildContext context, ScrollController controller)
  builder;

  @override
  ConsumerState<SectionScrollHost> createState() => _SectionScrollHostState();
}

class _SectionScrollHostState extends ConsumerState<SectionScrollHost> {
  final _controller = ScrollController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _scrollToTop() {
    if (!_controller.hasClients || _controller.offset <= 0) return;
    final duration = AppMotion.resolve(context, AppMotion.base);
    if (duration == Duration.zero) {
      _controller.jumpTo(0);
    } else {
      unawaited(
        _controller.animateTo(0, duration: duration, curve: AppMotion.standard),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<int>(
      sectionReselectProvider.select((counts) => counts[widget.path] ?? 0),
      (previous, next) {
        if (next > (previous ?? 0)) _scrollToTop();
      },
    );
    return widget.builder(context, _controller);
  }
}
