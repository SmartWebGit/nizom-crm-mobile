import 'package:nizom_crm_mobile/core/enums/day_lesson_status.dart';
import 'package:nizom_crm_mobile/l10n/app_localizations.dart';
import 'package:nizom_crm_mobile/shared/widgets/status_badge.dart';

/// Text and color of a day lesson's state on the staff home. A new state is added here only.
extension DayLessonStatusLabel on DayLessonStatus {
  String label(AppLocalizations l10n) => switch (this) {
    DayLessonStatus.bothMissing => l10n.deskLessonBothMissing,
    DayLessonStatus.topicMissing => l10n.deskLessonTopicMissing,
    DayLessonStatus.homeworkMissing => l10n.deskLessonHomeworkMissing,
    DayLessonStatus.inProgress => l10n.deskLessonInProgress,
    DayLessonStatus.notStarted => l10n.deskLessonNotStarted,
    DayLessonStatus.filled => l10n.deskLessonFilled,
  };

  StatusTone get tone => switch (this) {
    DayLessonStatus.bothMissing => StatusTone.error,
    DayLessonStatus.topicMissing ||
    DayLessonStatus.homeworkMissing => StatusTone.warning,
    DayLessonStatus.inProgress => StatusTone.info,
    DayLessonStatus.notStarted => StatusTone.neutral,
    DayLessonStatus.filled => StatusTone.success,
  };
}
