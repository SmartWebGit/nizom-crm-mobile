import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/shared/widgets/skeleton_group.dart';
import 'package:nizom_crm_mobile/shared/widgets/skeleton_standalone_pulse.dart';

/// A pulsing grey block shown while data loads. Inside a [SkeletonGroup] it shares the parent
/// controller instead of creating its own animation controller.
class SkeletonBox extends StatelessWidget {
  const SkeletonBox({
    super.key,
    this.width,
    this.height = 16,
    this.radius = AppRadius.md,
  });

  /// `null`: as wide as the parent allows (nothing where the width is unlimited, as in a `Row`).
  final double? width;
  final double height;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final box = DecoratedBox(
      decoration: BoxDecoration(
        color: context.appColors.skeleton,
        borderRadius: BorderRadius.circular(radius),
      ),
      child: SizedBox(
        width: width,
        height: height,
        // Without it a block in a centred `Column` is 0 wide, so the loading state is blank.
        child: width == null
            ? const LimitedBox(maxWidth: 0, child: SizedBox.expand())
            : null,
      ),
    );

    if (SkeletonGroup.contains(context)) {
      return box;
    }
    return SkeletonStandalonePulse(child: box);
  }
}
