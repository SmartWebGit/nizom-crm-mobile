import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/providers/user_profile_provider.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/widgets/student_comments_card.dart';
import 'package:nizom_crm_mobile/shared/widgets/async_block.dart';
import 'package:nizom_crm_mobile/shared/widgets/skeleton.dart';

/// Comments of the student card: the journal comments of the student (for a mentor, from his
/// groups only, `GET /api/Journal/student/{id}/comments`). A secondary block: empty or refused, it
/// is not drawn.
class StudentCardComments extends ConsumerWidget {
  const StudentCardComments({super.key, required this.studentId});

  final int studentId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return AsyncBlock(
      value: ref.watch(studentCommentsProvider(studentId)),
      loading: const Padding(
        padding: EdgeInsets.only(top: AppSpacing.s4),
        child: SkeletonTileList(itemCount: 2, avatar: false),
      ),
      isSecondary: true,
      isEmpty: (comments) => comments.isEmpty,
      onRetry: () => ref.invalidate(studentCommentsProvider(studentId)),
      data: (comments) => Padding(
        padding: const EdgeInsets.only(top: AppSpacing.s4),
        child: StudentCommentsCard(comments: comments),
      ),
    );
  }
}
