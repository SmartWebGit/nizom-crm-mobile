import 'package:nizom_crm_mobile/features/journal/domain/lesson_status.dart';
import 'package:nizom_crm_mobile/l10n/app_localizations.dart';
import 'package:nizom_crm_mobile/shared/widgets/status_badge.dart';

/// Text and color of a lesson status. A new status is added here and nowhere else.
extension LessonStatusLabel on LessonStatus {
  String label(AppLocalizations l10n) => switch (this) {
    LessonStatus.scheduled => l10n.journalLessonScheduled,
    LessonStatus.held => l10n.journalLessonHeld,
  };

  StatusTone get tone => switch (this) {
    LessonStatus.scheduled => StatusTone.info,
    LessonStatus.held => StatusTone.success,
  };
}
