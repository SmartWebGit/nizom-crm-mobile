import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/auth/auth_controller.dart';
import 'package:nizom_crm_mobile/core/enums/candidate_status.dart';
import 'package:nizom_crm_mobile/core/enums/candidate_status_label.dart';
import 'package:nizom_crm_mobile/core/enums/knowledge_level_label.dart';
import 'package:nizom_crm_mobile/core/enums/preferred_time_label.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/network/api_exception_l10n.dart';
import 'package:nizom_crm_mobile/core/permissions/app_action.dart';
import 'package:nizom_crm_mobile/core/permissions/permissions.dart';
import 'package:nizom_crm_mobile/core/subscription/subscription_provider.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/features/audit/presentation/audit_history_menu_item.dart';
import 'package:nizom_crm_mobile/features/audit/presentation/widgets/audit_history_sheet.dart';
import 'package:nizom_crm_mobile/features/candidates/domain/candidate.dart';
import 'package:nizom_crm_mobile/features/candidates/presentation/convert_candidate.dart';
import 'package:nizom_crm_mobile/features/candidates/presentation/providers/candidate_actions.dart';
import 'package:nizom_crm_mobile/features/candidates/presentation/widgets/candidate_phone_line.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_choice_chips.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_error_plate.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_select.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_sheet.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_sheet_frame.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_toast.dart';
import 'package:nizom_crm_mobile/shared/widgets/info_item.dart';
import 'package:nizom_crm_mobile/shared/widgets/sheet_submit.dart';
import 'package:nizom_crm_mobile/shared/widgets/status_badge.dart';

/// What the person picked in the sheet for the app to go on with once it is closed.
enum _NextStep { createStudent, history }

/// One application: the phones to ring (the person's and the parent's), what they want and how
/// they found the centre, and the status to move it on after the call (`PATCH
/// /api/candidates/{id}/status`). Who may not edit applications sees it without the status form.
/// "Add as a student" goes on to a form with the name and phones filled in ([convertCandidate]).
class CandidateSheet extends ConsumerStatefulWidget {
  const CandidateSheet({super.key, required this.candidate});

  final Candidate candidate;

  static Future<void> show(BuildContext context, Candidate candidate) async {
    // `true` after a saved status, a [_NextStep] when a second sheet has to follow this one.
    final result = await showAppSheet<Object>(
      context,
      builder: (_) => CandidateSheet(candidate: candidate),
    );
    if (result is! _NextStep || !context.mounted) return;
    switch (result) {
      case _NextStep.createStudent:
        await convertCandidate(context, candidate);
      case _NextStep.history:
        await AuditHistorySheet.show(
          context,
          entityType: 'Candidate',
          entityId: candidate.id,
          title: candidate.fullName,
        );
    }
  }

  @override
  ConsumerState<CandidateSheet> createState() => _CandidateSheetState();
}

class _CandidateSheetState extends ConsumerState<CandidateSheet>
    with SheetSubmit<CandidateSheet> {
  late CandidateStatus _status = widget.candidate.status;

  Future<void> _save() async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final status = _status;
    await submitAndClose(() async {
      await ref
          .read(candidateActionsProvider)
          .setStatus(widget.candidate.id, status);
      messenger.showSuccess(l10n.candidateStatusSaved(status.label(l10n)));
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final candidate = widget.candidate;
    final role = ref.watch(currentRoleProvider);
    final mayEdit = can(role, AppAction.candidatesEdit);
    final mayAddStudent =
        mayEdit &&
        can(role, AppAction.studentsCreate) &&
        candidate.status != CandidateStatus.converted;
    final isReadOnly = ref.watch(isReadOnlyProvider);
    final error = submitError;
    final age = candidate.age;
    const gap = SizedBox(height: AppSpacing.s3);

    final details = <(String, String?)>[
      (l10n.candidateCourse, candidate.courseName),
      (l10n.candidateAge, age == null ? null : l10n.profileAgeYears(age)),
      (l10n.candidatePreferredTime, candidate.preferredTime?.label(l10n)),
      (l10n.candidateLessonTime, candidate.lessonTime),
      (l10n.candidateLevel, candidate.knowledgeLevel?.label(l10n)),
      (l10n.candidateHowFound, candidate.howFoundUs),
      (l10n.candidateNotes, candidate.notes),
    ].where((item) => item.$2 != null).toList();

    final phone = candidate.phoneNumber;
    final parentPhone = candidate.parentPhoneNumber;

    return AppSheetFrame(
      title: candidate.fullName,
      subtitle: candidate.createdAt == null
          ? null
          : l10n.candidateCreatedOn(formatDate(candidate.createdAt)),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (phone != null) ...[
            CandidatePhoneLine(label: l10n.candidatePhone, phone: phone),
            gap,
          ],
          if (parentPhone != null) ...[
            CandidatePhoneLine(
              label: l10n.candidateParentPhone,
              phone: parentPhone,
            ),
            gap,
          ],
          for (final (label, value) in details) ...[
            InfoItem(label: label, value: value),
            gap,
          ],
          if (mayEdit) ...[
            const SizedBox(height: AppSpacing.s1),
            AppChoiceChips<CandidateStatus>(
              label: l10n.filterStatus,
              options: [
                for (final status in CandidateStatus.values)
                  AppSelectOption(value: status, label: status.label(l10n)),
              ],
              value: _status,
              enabled: !submitting && !isReadOnly,
              onChanged: (status) {
                setState(() => _status = status);
                clearSubmitError();
              },
            ),
            if (error != null) ...[
              gap,
              AppErrorPlate(
                message: formErrorMessage(
                  l10n,
                  error,
                  fallback: l10n.candidateStatusError,
                ),
              ),
            ],
            const SizedBox(height: AppSpacing.s5),
            AppButton(
              label: l10n.forgotSave,
              loading: submitting,
              locked: isReadOnly,
              onPressed: _status == candidate.status ? null : _save,
            ),
          ] else
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: StatusBadge(
                label: candidate.status.label(l10n),
                tone: candidate.status.tone,
              ),
            ),
          if (mayAddStudent) ...[
            const SizedBox(height: AppSpacing.s2),
            AppButton(
              label: l10n.candidateAddStudent,
              icon: LucideIcons.userRoundPlus,
              variant: AppButtonVariant.outline,
              locked: isReadOnly,
              onPressed: submitting
                  ? null
                  : () => Navigator.of(context).pop(_NextStep.createStudent),
            ),
          ],
          if (canViewAuditHistory(role)) ...[
            const SizedBox(height: AppSpacing.s2),
            AppButton(
              label: l10n.auditTitle,
              icon: LucideIcons.history,
              variant: AppButtonVariant.text,
              size: AppButtonSize.medium,
              onPressed: submitting
                  ? null
                  : () => Navigator.of(context).pop(_NextStep.history),
            ),
          ],
        ],
      ),
    );
  }
}
