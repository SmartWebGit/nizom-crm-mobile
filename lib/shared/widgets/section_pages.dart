import 'package:flutter/foundation.dart' show listEquals, setEquals;
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/shared/widgets/section_position.dart';
import 'package:nizom_crm_mobile/shared/widgets/skeleton.dart';

/// Hands [SectionPages] (built by the router) what `AppShell` knows: where the sections stand and
/// in which order this role sees them.
class SectionScope extends InheritedWidget {
  const SectionScope({
    super.key,
    required this.position,
    required this.order,
    required super.child,
  });

  final SectionPosition position;

  /// Indices of the router's branches, left to right as in the bar.
  final List<int> order;

  static SectionScope? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<SectionScope>();

  @override
  bool updateShouldNotify(SectionScope oldWidget) =>
      position != oldWidget.position || !listEquals(order, oldWidget.order);
}

/// The sections of the bottom bar side by side, like pages. All are kept alive, so a section keeps
/// its scroll, filters and open screens; only those the position shows are drawn.
class SectionPages extends StatefulWidget {
  const SectionPages({
    super.key,
    required this.currentIndex,
    required this.children,
  });

  /// The branch on screen.
  final int currentIndex;

  /// One navigator per branch of the router.
  final List<Widget> children;

  @override
  State<SectionPages> createState() => _SectionPagesState();
}

class _SectionPagesState extends State<SectionPages> {
  SectionScope? _scope;

  /// Branches that have been opened: the router builds the others only when they are.
  final _opened = <int>{};

  Set<int> _shown = const {};

  @override
  void initState() {
    super.initState();
    _opened.add(widget.currentIndex);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _scope?.position.animation.removeListener(_onMove);
    _scope = SectionScope.maybeOf(context);
    _scope?.position.animation.addListener(_onMove);
    _shown = _onScreen();
  }

  @override
  void didUpdateWidget(SectionPages oldWidget) {
    super.didUpdateWidget(oldWidget);
    _opened.add(widget.currentIndex);
    _shown = _onScreen();
  }

  @override
  void dispose() {
    _scope?.position.animation.removeListener(_onMove);
    super.dispose();
  }

  void _onMove() {
    final shown = _onScreen();
    if (!setEquals(shown, _shown)) setState(() => _shown = shown);
  }

  /// A branch the bar does not list stands alone.
  bool get _alone {
    final scope = _scope;
    return scope == null || !scope.order.contains(widget.currentIndex);
  }

  Set<int> _onScreen() {
    final scope = _scope;
    if (scope == null || _alone) return {widget.currentIndex};
    final value = scope.position.value;
    return {
      for (final (place, branch) in scope.order.indexed)
        if ((place - value).abs() < 1) branch,
    };
  }

  /// How far branch [index] stands from the middle, in widths.
  double _offset(int index) {
    final scope = _scope;
    if (scope == null || _alone) return 0;
    final place = scope.order.indexOf(index);
    return place < 0 ? 0 : place - scope.position.value;
  }

  /// Every section is wrapped the same way whether shown or not, so its state survives.
  Widget _page(int index) {
    final shown = _shown.contains(index);
    final current = index == widget.currentIndex;
    final direction = Directionality.of(context) == TextDirection.rtl ? -1 : 1;
    return Offstage(
      key: ValueKey<int>(index),
      offstage: !shown,
      child: SectionVisibility(
        visible: current,
        child: TickerMode(
          enabled: shown,
          child: ExcludeFocus(
            excluding: !current,
            child: IgnorePointer(
              ignoring: !current,
              child: AnimatedBuilder(
                animation:
                    _scope?.position.animation ?? kAlwaysCompleteAnimation,
                builder: (context, child) => FractionalTranslation(
                  translation: Offset(direction * _offset(index), 0),
                  child: child,
                ),
                // A finished layer: a moving page is not painted again.
                child: RepaintBoundary(
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      widget.children[index],
                      if (shown && !_opened.contains(index))
                        const SkeletonList(),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ClipRect(
      child: Stack(
        fit: StackFit.expand,
        children: [for (var i = 0; i < widget.children.length; i++) _page(i)],
      ),
    );
  }
}

/// Tells a screen whether its section is the one on screen.
class SectionVisibility extends InheritedWidget {
  const SectionVisibility({
    super.key,
    required this.visible,
    required super.child,
  });

  final bool visible;

  /// `true` outside the sections too. Reads once, without subscribing.
  static bool of(BuildContext context) =>
      context.getInheritedWidgetOfExactType<SectionVisibility>()?.visible ??
      true;

  @override
  bool updateShouldNotify(SectionVisibility oldWidget) =>
      visible != oldWidget.visible;
}
