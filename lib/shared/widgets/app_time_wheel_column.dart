import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/theme/app_haptics.dart';

/// One wheel of [AppTimeWheelSheet]: the numbers `00`..`count - 1` going round (after 23 comes 00).
/// Draws no highlight of its own: the sheet puts one blue plate behind both wheels.
class AppTimeWheelColumn extends StatefulWidget {
  const AppTimeWheelColumn({
    super.key,
    required this.count,
    required this.initial,
    required this.rowHeight,
    required this.semanticLabel,
    required this.onChanged,
  });

  /// 24 for hours, 60 for minutes.
  final int count;
  final int initial;
  final double rowHeight;

  /// "Hours" / "Minutes" for screen readers.
  final String semanticLabel;
  final ValueChanged<int> onChanged;

  @override
  State<AppTimeWheelColumn> createState() => _AppTimeWheelColumnState();
}

class _AppTimeWheelColumnState extends State<AppTimeWheelColumn> {
  late final FixedExtentScrollController _controller =
      FixedExtentScrollController(initialItem: widget.initial);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onChanged(int index) {
    // The wheel itself ticks on iOS; elsewhere the kit's tick does.
    if (Theme.of(context).platform != TargetPlatform.iOS) AppHaptics.tick();
    widget.onChanged(index % widget.count);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final style = theme.textTheme.headlineSmall?.copyWith(
      color: theme.colorScheme.onSurface,
    );

    return Semantics(
      label: widget.semanticLabel,
      child: CupertinoPicker.builder(
        scrollController: _controller,
        itemExtent: widget.rowHeight,
        backgroundColor: Colors.transparent,
        selectionOverlay: null,
        squeeze: 1.1,
        diameterRatio: 1.4,
        onSelectedItemChanged: _onChanged,
        // No childCount: the wheel goes round.
        itemBuilder: (context, index) => Center(
          child: Text(
            (index % widget.count).toString().padLeft(2, '0'),
            style: style,
          ),
        ),
      ),
    );
  }
}
