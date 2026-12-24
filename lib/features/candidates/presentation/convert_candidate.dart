import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/enums/candidate_status.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/features/candidates/domain/candidate.dart';
import 'package:nizom_crm_mobile/features/candidates/presentation/providers/candidate_actions.dart';
import 'package:nizom_crm_mobile/features/students/domain/student_prefill.dart';
import 'package:nizom_crm_mobile/features/students/presentation/widgets/student_form_sheet.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_toast.dart';

/// Makes a student of [candidate]: "New student" opens with the name and the phones of the
/// application, and once the student is added the application becomes "Became a student" by
/// itself. When only that last step fails, the student stays and a toast says what is left to do.
Future<void> convertCandidate(BuildContext context, Candidate candidate) async {
  final l10n = context.l10n;
  final messenger = ScaffoldMessenger.of(context);
  // Taken before the form: the list behind it may be reloaded while the person types.
  final actions = ProviderScope.containerOf(
    context,
    listen: false,
  ).read(candidateActionsProvider);

  final added = await StudentFormSheet.create(
    context,
    prefill: StudentPrefill(
      fullName: candidate.fullName,
      phone: candidate.phoneNumber,
      parentPhone: candidate.parentPhoneNumber,
    ),
  );
  if (!added) return;
  try {
    await actions.setStatus(candidate.id, CandidateStatus.converted);
  } on Object {
    messenger.showWarning(l10n.candidateConvertStatusError);
  }
}
