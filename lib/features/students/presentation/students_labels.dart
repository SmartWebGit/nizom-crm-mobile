import 'package:nizom_crm_mobile/features/students/domain/students_filter.dart';
import 'package:nizom_crm_mobile/l10n/app_localizations.dart';

/// The age brackets of the students' age chip in words.
extension StudentAgeRangeLabel on StudentAgeRange {
  String label(AppLocalizations l10n) => switch (this) {
    StudentAgeRange.under12 => l10n.studentAgeUnder12,
    StudentAgeRange.teen => l10n.studentAgeTeen,
    StudentAgeRange.young => l10n.studentAgeYoung,
    StudentAgeRange.adult => l10n.studentAgeAdult,
  };
}
