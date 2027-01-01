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

/// Drives a single shared breathing opacity pulse ([AppMotion.skeletonCurve]) for all [SkeletonBox]
/// widgets inside [child]. Stops its ticker completely when system animations are disabled.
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
  late final CurvedAnimation _curved = CurvedAnimation(
    parent: _controller,
    curve: AppMotion.skeletonCurve,
  );
  late final Animation<double> _opacity = Tween<double>(
    begin: 0.5,
    end: 1.0,
  ).animate(_curved);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (AppMotion.reduced(context)) {
      _controller
        ..stop()
        ..value = 1;
    } else if (!_controller.isAnimating) {
      _controller.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _curved.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scoped = _SkeletonGroupScope(child: widget.child);
    final label = widget.semanticLabel ?? context.l10n.loadingLabel;
    final body = AppMotion.reduced(context)
        ? scoped
        : FadeTransition(opacity: _opacity, child: scoped);

    return Semantics(label: label, excludeSemantics: true, child: body);
  }
}
