import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/center/selected_center_provider.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/network/api_exception_l10n.dart';
import 'package:nizom_crm_mobile/core/subscription/subscription_provider.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/profile/domain/student_profile_detail.dart';
import 'package:nizom_crm_mobile/features/students/domain/student_prefill.dart';
import 'package:nizom_crm_mobile/features/students/presentation/providers/student_actions.dart';
import 'package:nizom_crm_mobile/features/students/presentation/student_form_draft.dart';
import 'package:nizom_crm_mobile/features/students/presentation/widgets/student_form_fields.dart';
import 'package:nizom_crm_mobile/features/subscription/presentation/providers/subscription_status_provider.dart';
import 'package:nizom_crm_mobile/shared/forms/form_feedback.dart';
import 'package:nizom_crm_mobile/shared/forms/validate_form.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_error_plate.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_sheet.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_sheet_frame.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_toast.dart';
import 'package:nizom_crm_mobile/shared/widgets/sheet_submit.dart';
import 'package:nizom_crm_mobile/shared/widgets/unsaved_sheet_guard.dart';

/// "New student" and "Edit student" for the branch's staff: the name, the phone, the gender, the
/// birthday, the email and address, the parents, and on an edit the status. A new student gets a
/// login and a wallet; the login and password reach them by SMS.
class StudentFormSheet extends ConsumerStatefulWidget {
  const StudentFormSheet({super.key, this.student, this.prefill});

  /// The student to edit; `null` for a new one.
  final StudentProfileDetail? student;

  /// What is already known of a new student.
  final StudentPrefill? prefill;

  /// Opens "New student"; `true` when the student was added.
  static Future<bool> create(
    BuildContext context, {
    StudentPrefill? prefill,
  }) async =>
      await showAppSheet<bool>(
        context,
        guarded: true,
        builder: (_) => StudentFormSheet(prefill: prefill),
      ) ??
      false;

  static Future<void> edit(
    BuildContext context,
    StudentProfileDetail student,
  ) => showAppSheet<bool>(
    context,
    guarded: true,
    builder: (_) => StudentFormSheet(student: student),
  );

  @override
  ConsumerState<StudentFormSheet> createState() => _StudentFormSheetState();
}

class _StudentFormSheetState extends ConsumerState<StudentFormSheet>
    with SheetSubmit<StudentFormSheet> {
  final _formKey = GlobalKey<FormState>();
  late final _draft = StudentFormDraft(widget.student, prefill: widget.prefill);

  /// The person pressed the button once: an empty gender now says it is missing.
  bool _tried = false;

  @override
  void initState() {
    super.initState();
    // The student limit is asked again: someone may have been removed since it was loaded.
    if (widget.student == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) ref.invalidate(subscriptionStatusProvider);
      });
    }
  }

  @override
  void dispose() {
    _draft.dispose();
    super.dispose();
  }

  Future<void> _submit(int? centerId) async {
    setState(() => _tried = true);
    final valid = validateForm(_formKey);
    final gender = _draft.gender;
    // An edit sends the whole form: without a status the server would reset it to "active".
    final statusMissing = widget.student != null && _draft.status == null;
    if (!valid || gender == null || statusMissing) {
      return invalidFormFeedback();
    }
    final form = _draft.toForm(gender);
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final student = widget.student;
    final actions = ref.read(studentActionsProvider);
    await submitAndClose(() async {
      if (student == null) {
        await actions.create(form, centerId: centerId);
        messenger.showSuccess(l10n.studentCreated);
      } else {
        await actions.update(student.id, form);
        messenger.showSuccess(l10n.studentSaved);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final student = widget.student;
    final isNew = student == null;
    final centerId = ref.watch(effectiveCenterIdProvider);
    final noBranch = isNew && centerId == null;
    final subscription = isNew
        ? ref.watch(subscriptionStatusProvider).value
        : null;
    final limitReached = subscription?.studentLimitReached ?? false;
    final isReadOnly = ref.watch(isReadOnlyProvider);
    final enabled = !submitting && !isReadOnly && !noBranch;
    final error = submitError;
    const gap = SizedBox(height: AppSpacing.s3);

    return UnsavedSheetGuard(
      isBusy: submitting,
      values: () => _draft.values,
      child: AppSheetFrame(
        title: isNew ? l10n.studentCreateTitle : l10n.studentEditTitle,
        subtitle: isNew ? l10n.studentCreateSubtitle : student.fullName,
        child: Form(
          key: _formKey,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (noBranch) ...[
                AppErrorPlate(message: l10n.studentNoBranch),
                gap,
              ],
              if (limitReached) ...[
                AppErrorPlate(
                  message: l10n.studentLimitReached(
                    subscription!.studentsUsed,
                    subscription.studentCapacity,
                  ),
                ),
                gap,
              ],
              StudentFormFields(
                draft: _draft,
                isNew: isNew,
                enabled: enabled,
                tried: _tried,
                onEdited: clearSubmitError,
              ),
              if (error != null) ...[
                gap,
                AppErrorPlate(
                  message: formReasonMessage(
                    l10n,
                    error,
                    fallback: isNew
                        ? l10n.studentCreateError
                        : l10n.studentEditError,
                  ),
                ),
              ],
              const SizedBox(height: AppSpacing.s5),
              AppButton(
                label: isNew
                    ? l10n.studentCreateSubmit
                    : l10n.studentSaveSubmit,
                loading: submitting,
                locked: isReadOnly,
                onPressed: noBranch || limitReached || submitting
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
