import 'package:nizom_crm_mobile/features/journal/domain/comment_category.dart';
import 'package:nizom_crm_mobile/l10n/app_localizations.dart';

/// Text of a comment category. A new category is added here and nowhere else.
extension CommentCategoryLabel on CommentCategory {
  String label(AppLocalizations l10n) => switch (this) {
    CommentCategory.general => l10n.commentCategoryGeneral,
    CommentCategory.positive => l10n.commentCategoryPositive,
    CommentCategory.warning => l10n.commentCategoryWarning,
    CommentCategory.behavior => l10n.commentCategoryBehavior,
    CommentCategory.homework => l10n.commentCategoryHomework,
    CommentCategory.participation => l10n.commentCategoryParticipation,
  };
}
