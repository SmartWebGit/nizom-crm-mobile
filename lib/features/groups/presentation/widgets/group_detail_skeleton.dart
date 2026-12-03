import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/theme/screen_insets.dart';
import 'package:nizom_crm_mobile/shared/widgets/skeleton.dart';

/// The shape of the screen while the group loads: the title lines, the course card, the tabs.
class GroupDetailSkeleton extends StatelessWidget {
  const GroupDetailSkeleton({super.key});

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
        SkeletonBox(height: 220, radius: AppRadius.lg),
        SizedBox(height: AppSpacing.s4),
        SkeletonBox(height: 200, radius: AppRadius.lg),
      ],
    );
  }
}
