import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/shared/widgets/skeleton.dart';

/// Three grey rows while a table of the group loads.
class GroupTableSkeleton extends StatelessWidget {
  const GroupTableSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.all(AppSpacing.s3),
      child: Column(
        children: [
          SkeletonBox(height: AppSizes.row),
          SizedBox(height: AppSpacing.s2),
          SkeletonBox(height: AppSizes.row),
          SizedBox(height: AppSpacing.s2),
          SkeletonBox(height: AppSizes.row),
        ],
      ),
    );
  }
}
