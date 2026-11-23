import 'package:nizom_crm_mobile/features/journal/domain/lesson_type.dart';
import 'package:nizom_crm_mobile/l10n/app_localizations.dart';

/// Text of a lesson type. A new type is added here and nowhere else.
extension LessonTypeLabel on LessonType {
  String label(AppLocalizations l10n) => switch (this) {
    LessonType.regular => l10n.lessonTypeRegular,
    LessonType.exam => l10n.lessonTypeExam,
    LessonType.test => l10n.lessonTypeTest,
    LessonType.practice => l10n.lessonTypePractice,
  };
}
