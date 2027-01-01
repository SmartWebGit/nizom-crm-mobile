import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/profile/domain/student_journal_comment.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/widgets/student_comment_row.dart';
import 'package:nizom_crm_mobile/features/student/presentation/providers/student_comments_provider.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_back_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_card.dart';
import 'package:nizom_crm_mobile/shared/widgets/paged_list_view.dart';

/// A made-up comment for the first-load skeleton: only the shape of its texts is drawn.
const _skeletonComment = StudentJournalComment(
  id: 0,
  groupName: 'English Intermediate B1',
  comment: 'Хорошо отвечал на уроке, домашнее задание сделано',
  commentCategory: 0,
  commentAuthorName: 'Одинаева Нигина',
);

/// Every mentor comment to the student, page by page, newest first
/// (`GET /api/Journal/student/{id}/comments`). Opened from the profile's "Study" group.
class StudentCommentsScreen extends ConsumerWidget {
  const StudentCommentsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;

    return Scaffold(
      appBar: AppBar(
        leading: const AppBackButton(),
        leadingWidth: AppBackButton.width,
        title: Text(l10n.studentMentorCommentsTitle),
      ),
      body: SafeArea(
        top: false,
        child: PagedListView<StudentJournalComment>(
          value: ref.watch(studentAllCommentsProvider),
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.screenH,
            AppSpacing.s3,
            AppSpacing.screenH,
            AppSpacing.s5,
          ),
          separatorHeight: AppSpacing.s2,
          emptyMessage: l10n.studentEmptyComments,
          placeholder: _skeletonComment,
          onRefresh: () => ref.refresh(studentAllCommentsProvider.future),
          onLoadMore: () =>
              ref.read(studentAllCommentsProvider.notifier).loadMore(),
          itemBuilder: (context, comment) =>
              AppCard(child: StudentCommentRow(comment: comment)),
        ),
      ),
    );
  }
}
