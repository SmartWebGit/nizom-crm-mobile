import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/profile/domain/student_self_profile.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/widgets/profile_card_header.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/widgets/profile_list_sheet.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/widgets/student_comment_row.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_card.dart';

/// "Mentor comments": the three latest; "All" opens [onShowAll] when given (the student's own
/// screen with every page), else the loaded ones in a sheet.
class StudentCommentsCard extends StatelessWidget {
  const StudentCommentsCard({
    super.key,
    required this.comments,
    this.onShowAll,
  });

  final List<StudentJournalComment> comments;
  final VoidCallback? onShowAll;

  /// The cabinet loads 20 comments for these three, so "All" appears whenever there are more.
  static const int _previewCount = 3;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final preview = comments.take(_previewCount).toList(growable: false);

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ProfileCardHeader(
            title: l10n.studentMentorCommentsTitle,
            onShowAll: comments.length <= _previewCount
                ? null
                : onShowAll ??
                      () => showProfileListSheet(
                        context,
                        title: l10n.studentMentorCommentsTitle,
                        items: comments,
                        itemBuilder: (_, comment) =>
                            StudentCommentRow(comment: comment),
                        initialChildSize: 0.65,
                        minChildSize: 0.4,
                        maxChildSize: 0.9,
                      ),
          ),
          const SizedBox(height: AppSpacing.s3),
          for (var i = 0; i < preview.length; i++) ...[
            if (i > 0) const Divider(height: AppSpacing.s4),
            StudentCommentRow(comment: preview[i]),
          ],
        ],
      ),
    );
  }
}
