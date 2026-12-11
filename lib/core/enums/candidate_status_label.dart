import 'package:nizom_crm_mobile/core/enums/candidate_status.dart';
import 'package:nizom_crm_mobile/l10n/app_localizations.dart';
import 'package:nizom_crm_mobile/shared/widgets/status_badge.dart';

/// Text and color of an application's status. A new status is added here only.
extension CandidateStatusLabel on CandidateStatus {
  String label(AppLocalizations l10n) => switch (this) {
    CandidateStatus.fresh => l10n.candidateStatusNew,
    CandidateStatus.contacted => l10n.candidateStatusContacted,
    CandidateStatus.trial => l10n.candidateStatusTrial,
    CandidateStatus.converted => l10n.candidateStatusConverted,
    CandidateStatus.rejected => l10n.candidateStatusRejected,
  };

  StatusTone get tone => switch (this) {
    CandidateStatus.fresh => StatusTone.info,
    CandidateStatus.contacted => StatusTone.neutral,
    CandidateStatus.trial => StatusTone.warning,
    CandidateStatus.converted => StatusTone.success,
    CandidateStatus.rejected => StatusTone.error,
  };
}
