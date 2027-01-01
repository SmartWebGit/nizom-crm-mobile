import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_motion.dart';

class _SkeletonGroupScope extends InheritedWidget {
  const _SkeletonGroupScope({required super.child});

  static bool isInside(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_SkeletonGroupScope>() != null;

  @override
  bool updateShouldNotify(_SkeletonGroupScope oldWidget) => false;
}

/// Drives a single shared opacity pulse for all [SkeletonBox] widgets inside [child] and exposes
/// one accessible "Loading" semantics node for the whole placeholder block.
class SkeletonGroup extends StatefulWidget {
  const SkeletonGroup({super.key, required this.child, this.semanticLabel});

  final Widget child;
  final String? semanticLabel;

  /// Whether [context] is inside a group: a [SkeletonBox] there uses the group's pulse.
  static bool contains(BuildContext context) =>
      _SkeletonGroupScope.isInside(context);

  @override
  State<SkeletonGroup> createState() => _SkeletonGroupState();
}

class _SkeletonGroupState extends State<SkeletonGroup>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: AppMotion.skeletonPulse,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (AppMotion.reduced(context)) {
      _controller.stop();
    } else if (!_controller.isAnimating) {
      _controller.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scoped = _SkeletonGroupScope(child: widget.child);
    final label = widget.semanticLabel ?? context.l10n.loadingLabel;
    final body = AppMotion.reduced(context)
        ? scoped
        : FadeTransition(
            opacity: Tween<double>(begin: 0.5, end: 1).animate(_controller),
            child: scoped,
          );

    return Semantics(label: label, excludeSemantics: true, child: body);
  }
}
