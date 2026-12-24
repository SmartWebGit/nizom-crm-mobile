import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/theme/app_motion.dart';

/// The panels of `FolderTabs.kept`: the [selected] one is on the screen, the ones opened before
/// wait behind it as they were left (their data, what was unfolded). A waiting panel takes no room,
/// is not drawn and does not tick; one never opened is not built at all.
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

class _FolderTabPanelsState<T> extends State<FolderTabPanels<T>> {
  /// The panel the card opens with: it is simply there, only a switched one fades in.
  late final T _first;
  final Set<T> _opened = {};

  @override
  void initState() {
    super.initState();
    _first = widget.selected;
    _opened.add(widget.selected);
  }

  @override
  void didUpdateWidget(FolderTabPanels<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    _opened
      ..add(widget.selected)
      ..removeWhere((tab) => !widget.tabs.contains(tab));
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
          child: TweenAnimationBuilder<double>(
            tween: Tween(begin: tab == _first ? 1 : 0, end: shown ? 1 : 0),
            duration: AppMotion.resolve(context, AppMotion.base),
            curve: AppMotion.curve,
            builder: (_, opacity, child) =>
                Opacity(opacity: opacity, child: child),
            child: widget.builder(tab),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [for (final tab in _opened) _panel(context, tab)],
  );
}
