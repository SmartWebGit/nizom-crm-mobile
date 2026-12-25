import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/navigation/app_modules.dart';
import 'package:nizom_crm_mobile/core/network/api_exception.dart';
import 'package:nizom_crm_mobile/core/network/api_exception_l10n.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/providers/user_profile_provider.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/widgets/student_comment_row.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_card.dart';
import 'package:nizom_crm_mobile/shared/widgets/block_error_card.dart';

/// Up to 3 newest mentor comments on the student's home, with "All" opening the full paged list.
/// Hidden while loading or when empty so the screen never jumps for a secondary block.
class StudentHomeCommentsBlock extends ConsumerWidget {
  const StudentHomeCommentsBlock({super.key, required this.studentId});

  final int studentId;

  static const int _maxShown = 3;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final value = ref.watch(studentCommentsProvider(studentId));
    if (value.hasError && !value.hasValue) {
      final error = value.error!;
      if (error is ApiException && error.kind == ApiErrorKind.forbidden) {
        return const SizedBox.shrink();
      }
      return Padding(
        padding: const EdgeInsets.only(top: AppSpacing.s4),
        child: BlockErrorCard(
          message: errorMessage(l10n, error),
          onRetry: () => ref.invalidate(studentCommentsProvider(studentId)),
        ),
      );
    }

    final comments = value.value;
    if (comments == null || comments.isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.s4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n.studentMentorCommentsTitle,
                  style: theme.textTheme.titleSmall,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (comments.length > _maxShown) ...[
                const SizedBox(width: AppSpacing.s2),
                AppButton(
                  label: l10n.showAll,
                  variant: AppButtonVariant.text,
                  size: AppButtonSize.small,
                  expanded: false,
                  onPressed: () => context.push(AppRoutes.studentComments),
                ),
              ],
            ],
          ),
          const SizedBox(height: AppSpacing.s1h),
          for (final comment in comments.take(_maxShown))
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.s1h),
              child: AppCard(child: StudentCommentRow(comment: comment)),
            ),
        ],
      ),
    );
  }
}
