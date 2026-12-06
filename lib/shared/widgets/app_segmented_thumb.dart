import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/theme/app_motion.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';

/// The raised plate under the selected option. It slides from option to option instead of
/// jumping, so the eye follows the choice.
class AppSegmentedThumb extends StatelessWidget {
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
  Widget build(BuildContext context) {
    // -1 is the left edge, 1 the right edge of the track.
    final x = count == 1 ? 0.0 : -1 + 2 * index / (count - 1);
    return AnimatedAlign(
      alignment: Alignment(x, 0),
      duration: AppMotion.resolve(context, AppMotion.base),
      curve: AppMotion.curve,
      child: FractionallySizedBox(
        widthFactor: 1 / count,
        heightFactor: 1,
        child: Padding(
          padding: const EdgeInsets.only(bottom: AppSizes.edgeTile),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(radius),
              boxShadow: [
                BoxShadow(
                  color: edge,
                  offset: const Offset(0, AppSizes.edgeTile),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
