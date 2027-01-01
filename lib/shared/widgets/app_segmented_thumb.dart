import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/theme/app_motion.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';

/// The raised plate under the selected option: glides on GPU [Transform.translate] with
/// [AppMotion.controlSpring] so rapid taps stay fluid, interruptible and RTL-aware without
/// per-frame relayout.
class AppSegmentedThumb extends StatefulWidget {
  const AppSegmentedThumb({
    super.key,
    required this.index,
    required this.count,
    required this.color,
    required this.edge,
    required this.radius,
  });

  final int index;
  final int count;
  final Color color;
  final Color edge;
  final double radius;

  @override
  State<AppSegmentedThumb> createState() => _AppSegmentedThumbState();
}

class _AppSegmentedThumbState extends State<AppSegmentedThumb>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pos = AnimationController.unbounded(
    vsync: this,
    value: widget.index.toDouble(),
  );

  @override
  void didUpdateWidget(AppSegmentedThumb oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.index == oldWidget.index && widget.count == oldWidget.count) {
      return;
    }
    final target = widget.index.toDouble();
    if (AppMotion.reduced(context)) {
      _pos
        ..stop()
        ..value = target;
      return;
    }
    _pos.animateWith(
      AppMotion.spring(
        AppMotion.controlSpring,
        from: _pos.value,
        to: target,
        velocity: _pos.isAnimating ? _pos.velocity : 0,
      ),
    );
  }

  @override
  void dispose() {
    _pos.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    final maxIndex = (widget.count - 1).toDouble();
    final plate = Padding(
      padding: const EdgeInsets.only(bottom: AppSizes.edgeTile),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: widget.color,
          borderRadius: BorderRadius.circular(widget.radius),
          boxShadow: [
            BoxShadow(
              color: widget.edge,
              offset: const Offset(0, AppSizes.edgeTile),
            ),
          ],
        ),
      ),
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final slotWidth = widget.count <= 0
            ? constraints.maxWidth
            : constraints.maxWidth / widget.count;
        return Align(
          alignment: Alignment.centerLeft,
          child: AnimatedBuilder(
            animation: _pos,
            child: SizedBox(
              width: slotWidth,
              height: double.infinity,
              child: plate,
            ),
            builder: (context, child) {
              final clamped = _pos.value.clamp(-0.08, maxIndex + 0.08);
              final dx = (isRtl ? maxIndex - clamped : clamped) * slotWidth;
              return Transform.translate(offset: Offset(dx, 0), child: child);
            },
          ),
        );
      },
    );
  }
}
