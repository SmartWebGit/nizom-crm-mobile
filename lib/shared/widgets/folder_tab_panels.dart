import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/theme/app_motion.dart';

/// The panels of `FolderTabs.kept`: the [selected] one is on the screen, the ones opened before
/// wait behind it as they were left (their data, what was unfolded). A waiting panel takes no room,
/// is not drawn and does not tick; one never opened is not built at all.
///
/// Uses a single shared `FadeTransition` (GPU alpha, no offscreen `Opacity` layer) so returning to
/// a previously opened tab fades in smoothly every time without remounting its state.
class FolderTabPanels<T> extends StatefulWidget {
  const FolderTabPanels({
    super.key,
    required this.tabs,
    required this.selected,
    required this.builder,
  });

  /// The tabs there are now: the panel of a tab that is gone goes with it.
  final List<T> tabs;
  final T selected;
  final Widget Function(T tab) builder;

  @override
  State<FolderTabPanels<T>> createState() => _FolderTabPanelsState<T>();
}

class _FolderTabPanelsState<T> extends State<FolderTabPanels<T>>
    with SingleTickerProviderStateMixin {
  final Set<T> _opened = {};
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: AppMotion.base,
    value: 1,
  );
  late final CurvedAnimation _fade = CurvedAnimation(
    parent: _controller,
    curve: AppMotion.enter,
  );

  @override
  void initState() {
    super.initState();
    _opened.add(widget.selected);
  }

  @override
  void didUpdateWidget(FolderTabPanels<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    _opened
      ..add(widget.selected)
      ..removeWhere((tab) => !widget.tabs.contains(tab));
    if (widget.selected != oldWidget.selected) {
      if (AppMotion.reduced(context)) {
        _controller.value = 1;
      } else {
        _controller.forward(from: 0);
      }
    }
  }

  @override
  void dispose() {
    _fade.dispose();
    _controller.dispose();
    super.dispose();
  }

  Widget _panel(BuildContext context, T tab) {
    final shown = tab == widget.selected;
    return Offstage(
      key: ValueKey<T>(tab),
      offstage: !shown,
      child: TickerMode(
        enabled: shown,
        child: ExcludeFocus(
          excluding: !shown,
          child: FadeTransition(
            opacity: shown ? _fade : kAlwaysCompleteAnimation,
            child: widget.builder(tab),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => AnimatedSize(
    duration: AppMotion.resolve(context, AppMotion.base),
    curve: AppMotion.standard,
    alignment: Alignment.topCenter,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [for (final tab in _opened) _panel(context, tab)],
    ),
  );
}
