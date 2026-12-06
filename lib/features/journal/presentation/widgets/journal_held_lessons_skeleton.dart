import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/shared/widgets/skeleton.dart';

/// Three grey rows while the month's lessons load.
/// The lessons of the "mark as held" sheet while they load.
class JournalHeldLessonsSkeleton extends StatelessWidget {
  const JournalHeldLessonsSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SkeletonBox(height: AppSpacing.s5),
        SizedBox(height: AppSpacing.s3),
        SkeletonBox(height: AppSpacing.s5),
        SizedBox(height: AppSpacing.s3),
        SkeletonBox(height: AppSpacing.s5),
      ],
    );
  }
}
