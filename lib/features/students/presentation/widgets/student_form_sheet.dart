import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/center/selected_center_provider.dart';
import 'package:nizom_crm_mobile/core/enums/gender.dart';
import 'package:nizom_crm_mobile/core/enums/gender_label.dart';
import 'package:nizom_crm_mobile/core/enums/group_status.dart';
import 'package:nizom_crm_mobile/core/enums/group_status_label.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/network/api_exception_l10n.dart';
import 'package:nizom_crm_mobile/core/subscription/subscription_provider.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/people/presentation/widgets/required_chips_field.dart';
import 'package:nizom_crm_mobile/features/profile/domain/student_profile_detail.dart';
import 'package:nizom_crm_mobile/features/students/domain/student_form.dart';
import 'package:nizom_crm_mobile/features/students/presentation/guardian_draft.dart';
import 'package:nizom_crm_mobile/features/students/presentation/providers/student_actions.dart';
import 'package:nizom_crm_mobile/features/students/presentation/student_form_draft.dart';
import 'package:nizom_crm_mobile/features/students/presentation/widgets/student_guardians_field.dart';
import 'package:nizom_crm_mobile/features/subscription/presentation/providers/subscription_status_provider.dart';
import 'package:nizom_crm_mobile/shared/forms/form_feedback.dart';
import 'package:nizom_crm_mobile/shared/forms/validate_form.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_date_picker_field.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_error_plate.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_select.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_sheet.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_sheet_frame.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_text_field.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_toast.dart';
import 'package:nizom_crm_mobile/shared/widgets/sheet_submit.dart';
import 'package:nizom_crm_mobile/shared/widgets/unsaved_sheet_guard.dart';

/// "New student" and "Edit student" for the branch's staff: the name, the phone, the gender, the
/// birthday, the email and address, the parents, and on an edit the status. A new student gets a
/// login and a wallet; the login and password reach them by SMS.
class StudentFormSheet extends ConsumerStatefulWidget {
  const StudentFormSheet({super.key, this.student});

  /// The student to edit; `null` for a new one.
  final StudentProfileDetail? student;

  static Future<void> create(BuildContext context) => showAppSheet<bool>(
    context,
    guarded: true,
    builder: (_) => const StudentFormSheet(),
  );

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
  late final _draft = StudentFormDraft(widget.student);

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

  /// Changes a field; taking the last refusal off the screen rebuilds the form.
  void _edit(VoidCallback change) {
    change();
    clearSubmitError();
  }

  void _removeGuardian(GuardianDraft draft) {
    _edit(() => _draft.guardians.remove(draft));
    // After the frame: the row that used the text box is gone by then.
    WidgetsBinding.instance.addPostFrameCallback((_) => draft.dispose());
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
              AppTextField(
                controller: _draft.name,
                label: l10n.studentFormName,
                hint: l10n.studentFormNameHint,
                enabled: enabled,
                textInputAction: TextInputAction.next,
                autofillHints: const [AutofillHints.name],
                inputFormatters: [
                  LengthLimitingTextInputFormatter(StudentFormRules.nameMax),
                ],
                onChanged: (_) => clearSubmitError(),
                validator: (value) => StudentFormRules.validName(value ?? '')
                    ? null
                    : l10n.studentFormNameInvalid,
              ),
              gap,
              AppTextField(
                controller: _draft.phone,
                label: l10n.fieldPhone,
                hint: '+992',
                prefixIcon: LucideIcons.phone,
                keyboardType: TextInputType.phone,
                enabled: enabled,
                textInputAction: TextInputAction.next,
                onChanged: (_) => clearSubmitError(),
                validator: (value) => StudentFormRules.validPhone(value ?? '')
                    ? null
                    : l10n.studentFormPhoneInvalid,
              ),
              gap,
              RequiredChipsField<Gender>(
                label: l10n.fieldGender,
                options: [
                  for (final gender in Gender.values)
                    AppSelectOption(value: gender, label: gender.label(l10n)),
                ],
                value: _draft.gender,
                enabled: enabled,
                onChanged: (gender) => _edit(() => _draft.gender = gender),
                missing: _tried && _draft.gender == null,
                missingText: l10n.studentFormGenderMissing,
              ),
              gap,
              AppDatePickerField.birthday(
                label: l10n.fieldBirthday,
                hint: l10n.fieldOptional,
                value: _draft.birthday,
                enabled: enabled,
                onChanged: (day) => _edit(() => _draft.birthday = day),
                onCleared: () => _edit(() => _draft.birthday = null),
              ),
              gap,
              AppTextField(
                controller: _draft.email,
                label: l10n.fieldEmail,
                hint: l10n.fieldOptional,
                keyboardType: TextInputType.emailAddress,
                enabled: enabled,
                textInputAction: TextInputAction.next,
                onChanged: (_) => clearSubmitError(),
                validator: (value) =>
                    StudentFormRules.validOptionalEmail(value ?? '')
                    ? null
                    : l10n.studentFormEmailInvalid,
              ),
              gap,
              AppTextField(
                controller: _draft.address,
                label: l10n.fieldAddress,
                hint: l10n.fieldOptional,
                enabled: enabled,
                inputFormatters: [
                  LengthLimitingTextInputFormatter(StudentFormRules.addressMax),
                ],
                onChanged: (_) => clearSubmitError(),
              ),
              gap,
              StudentGuardiansField(
                drafts: _draft.guardians,
                enabled: enabled,
                onEdited: clearSubmitError,
                onAdd: () => _edit(() => _draft.guardians.add(GuardianDraft())),
                onRemove: _removeGuardian,
                onRelation: (draft, relation) =>
                    _edit(() => draft.relation = relation),
              ),
              if (!isNew) ...[
                gap,
                RequiredChipsField<GroupStatus>(
                  label: l10n.studentFormStatus,
                  options: [
                    for (final status in GroupStatus.values)
                      AppSelectOption(value: status, label: status.label(l10n)),
                  ],
                  value: _draft.status,
                  enabled: enabled,
                  onChanged: (status) => _edit(() => _draft.status = status),
                  missing: _tried && _draft.status == null,
                  missingText: l10n.studentFormStatusMissing,
                ),
              ],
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
