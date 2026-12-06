import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/shared/widgets/kpi_grid.dart';
import 'package:nizom_crm_mobile/shared/widgets/skeleton.dart';

/// The 2 x 2 numbers of a profile while they load.
class ProfileKpiSkeleton extends StatelessWidget {
  const ProfileKpiSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return const KpiGrid(
      children: [
        SkeletonBox(height: 84, radius: AppRadius.lg),
        SkeletonBox(height: 84, radius: AppRadius.lg),
        SkeletonBox(height: 84, radius: AppRadius.lg),
        SkeletonBox(height: 84, radius: AppRadius.lg),
      ],
    );
  }
}
