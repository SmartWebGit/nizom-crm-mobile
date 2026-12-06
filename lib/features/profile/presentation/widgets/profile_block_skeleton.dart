import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_card.dart';
import 'package:nizom_crm_mobile/shared/widgets/skeleton.dart';

/// A profile card while it loads: a title bar and [lines] text bars.
class ProfileBlockSkeleton extends StatelessWidget {
  const ProfileBlockSkeleton({super.key, required this.lines});

  final int lines;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SkeletonBox(width: 140, height: 18),
          for (var i = 0; i < lines; i++) ...[
            const SizedBox(height: AppSpacing.s3),
            SkeletonBox(width: i.isEven ? 240 : 180, height: 14),
          ],
        ],
      ),
    );
  }
}
