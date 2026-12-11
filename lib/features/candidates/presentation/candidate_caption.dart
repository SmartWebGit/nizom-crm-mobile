import 'package:nizom_crm_mobile/core/enums/preferred_time_label.dart';
import 'package:nizom_crm_mobile/features/candidates/domain/candidate.dart';
import 'package:nizom_crm_mobile/l10n/app_localizations.dart';

/// What an application is about in one line: the course, the age, the part of the day
/// (`English · 14 лет · Вечер`). Empty when nothing is filled in.
String candidateCaption(AppLocalizations l10n, Candidate candidate) {
  final age = candidate.age;
  return [
    ?candidate.courseName,
    if (age != null) l10n.profileAgeYears(age),
    ?candidate.preferredTime?.label(l10n),
  ].join(' · ');
}
