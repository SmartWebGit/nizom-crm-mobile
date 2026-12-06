import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/theme/screen_insets.dart';
import 'package:nizom_crm_mobile/shared/widgets/skeleton.dart';

/// The shape of the screen while the cluster loads: the title lines, the facts, the rows.
class ClusterGroupSkeleton extends StatelessWidget {
  const ClusterGroupSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      physics: const NeverScrollableScrollPhysics(),
      padding: context.screenPadding,
      children: const [
        SkeletonBox(width: 220, height: 30),
        SizedBox(height: AppSpacing.s2),
        SkeletonBox(width: 260),
        SizedBox(height: AppSpacing.s4),
        SkeletonBox(height: 72, radius: AppRadius.lg),
        SizedBox(height: AppSpacing.s4),
        SkeletonBox(height: 96),
        SizedBox(height: AppSpacing.s1h),
        SkeletonBox(height: 96),
      ],
    );
  }
}
