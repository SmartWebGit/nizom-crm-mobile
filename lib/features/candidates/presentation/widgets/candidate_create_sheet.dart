import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/center/selected_center_provider.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/network/api_exception_l10n.dart';
import 'package:nizom_crm_mobile/core/subscription/subscription_provider.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/candidates/presentation/candidate_form_draft.dart';
import 'package:nizom_crm_mobile/features/candidates/presentation/providers/candidate_actions.dart';
import 'package:nizom_crm_mobile/features/candidates/presentation/widgets/candidate_form_fields.dart';
import 'package:nizom_crm_mobile/shared/forms/form_feedback.dart';
import 'package:nizom_crm_mobile/shared/forms/validate_form.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_error_plate.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_sheet.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_sheet_frame.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_toast.dart';
import 'package:nizom_crm_mobile/shared/widgets/sheet_submit.dart';
import 'package:nizom_crm_mobile/shared/widgets/unsaved_sheet_guard.dart';

/// "New application" for someone who called or came in: the name, the phones, the age, the level
/// and the part of the day, and if known the course, the exact hours, where they heard of the
/// centre and a note. It goes in as "New" for the branch the person works in (a SuperAdmin's
/// picked one).
class CandidateCreateSheet extends ConsumerStatefulWidget {
  const CandidateCreateSheet({super.key});

  static Future<void> show(BuildContext context) => showAppSheet<bool>(
    context,
    guarded: true,
    builder: (_) => const CandidateCreateSheet(),
  );

  @override
  ConsumerState<CandidateCreateSheet> createState() =>
      _CandidateCreateSheetState();
}

class _CandidateCreateSheetState extends ConsumerState<CandidateCreateSheet>
    with SheetSubmit<CandidateCreateSheet> {
  final _formKey = GlobalKey<FormState>();
  final _draft = CandidateFormDraft();
  bool _tried = false;

  @override
  void dispose() {
    _draft.dispose();
    super.dispose();
  }

  Future<void> _submit(int centerId) async {
    setState(() => _tried = true);
    final valid = validateForm(_formKey);
    final form = _draft.toForm();
    if (!valid || form == null) return invalidFormFeedback();
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    await submitAndClose(() async {
      await ref.read(candidateActionsProvider).create(form, centerId: centerId);
      messenger.showSuccess(l10n.candidateCreated);
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final centerId = ref.watch(effectiveCenterIdProvider);
    final isReadOnly = ref.watch(isReadOnlyProvider);
    final error = submitError;
    const gap = SizedBox(height: AppSpacing.s3);

    return UnsavedSheetGuard(
      isBusy: submitting,
      values: () => _draft.values,
      child: AppSheetFrame(
        title: l10n.candidateCreate,
        subtitle: l10n.candidateCreateSubtitle,
        child: Form(
          key: _formKey,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (centerId == null) ...[
                AppErrorPlate(message: l10n.candidateNoBranch),
                gap,
              ],
              CandidateFormFields(
                draft: _draft,
                enabled: !submitting && !isReadOnly && centerId != null,
                tried: _tried,
                onEdited: clearSubmitError,
              ),
              if (error != null) ...[
                gap,
                AppErrorPlate(
                  message: formErrorMessage(
                    l10n,
                    error,
                    fallback: l10n.candidateCreateError,
                  ),
                ),
              ],
              const SizedBox(height: AppSpacing.s5),
              AppButton(
                label: l10n.candidateCreateSubmit,
                loading: submitting,
                locked: isReadOnly,
                onPressed: centerId == null || submitting
                    ? null
                    : () => _submit(centerId),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
