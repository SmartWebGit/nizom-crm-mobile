import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/shared/widgets/skeleton.dart';

/// The student card of a group while it loads.
class GroupStudentSkeleton extends StatelessWidget {
  const GroupStudentSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.all(AppSpacing.screenH),
      child: SkeletonGroup(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SkeletonBox(height: AppSpacing.s6),
            SizedBox(height: AppSpacing.s3),
            SkeletonBox(height: AppSpacing.s6),
            SizedBox(height: AppSpacing.s3),
            SkeletonBox(height: AppSpacing.s6),
          ],
        ),
      ),
    );
  }
}
