import 'package:flutter/material.dart';
import 'package:nizom_crm_mobile/core/router/tab_page.dart';
import 'package:nizom_crm_mobile/core/theme/app_motion.dart';

/// The sections of the bottom bar, all kept alive, one on screen: a section keeps its scroll,
/// filters and open screens while the person is in another one. A switch slides along the bar
/// ([TabSlideTransition]); with "remove animations" on in the system it is instant.
class SectionStack extends StatefulWidget {
  const SectionStack({
    super.key,
    required this.currentIndex,
    required this.children,
  });

  final int currentIndex;

  /// One navigator per section, in a fixed order.
  final List<Widget> children;

  @override
  State<SectionStack> createState() => _SectionStackState();
}

class _SectionStackState extends State<SectionStack>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: AppMotion.tab,
    value: 1,
  )..addStatusListener(_onStatus);

  /// The section that is still fading out.
  int? _leaving;

  void _onStatus(AnimationStatus status) {
    if (status == AnimationStatus.completed && _leaving != null) {
      setState(() => _leaving = null);
    }
  }

  @override
  void didUpdateWidget(SectionStack oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.currentIndex == widget.currentIndex) return;
    if (AppMotion.reduced(context)) {
      _leaving = null;
      _controller.value = 1;
      return;
    }
    _leaving = oldWidget.currentIndex;
    _controller.forward(from: 0);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  /// Every section is wrapped the same way whether shown or not, so its state survives.
  Widget _section(int index) {
    final visible = index == widget.currentIndex;
    final leaving = index == _leaving;
    return Offstage(
      key: ValueKey<int>(index),
      offstage: !visible && !leaving,
      child: SectionVisibility(
        visible: visible,
        child: TickerMode(
          enabled: visible || leaving,
          child: ExcludeFocus(
            excluding: !visible,
            child: IgnorePointer(
              ignoring: !visible,
              child: TabSlideTransition(
                animation: visible ? _controller : kAlwaysCompleteAnimation,
                secondaryAnimation: leaving
                    ? _controller
                    : kAlwaysDismissedAnimation,
                child: widget.children[index],
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [for (var i = 0; i < widget.children.length; i++) _section(i)],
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
