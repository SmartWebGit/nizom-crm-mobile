import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/center/selected_center_provider.dart';
import 'package:nizom_crm_mobile/core/enums/gender.dart';
import 'package:nizom_crm_mobile/core/enums/gender_label.dart';
import 'package:nizom_crm_mobile/core/enums/group_status.dart';
import 'package:nizom_crm_mobile/core/enums/group_status_label.dart';
import 'package:nizom_crm_mobile/core/enums/guardian_relation.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/network/api_exception_l10n.dart';
import 'package:nizom_crm_mobile/core/subscription/subscription_provider.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/profile/domain/student_profile_detail.dart';
import 'package:nizom_crm_mobile/features/students/domain/student_form.dart';
import 'package:nizom_crm_mobile/features/students/presentation/guardian_draft.dart';
import 'package:nizom_crm_mobile/features/students/presentation/providers/student_actions.dart';
import 'package:nizom_crm_mobile/features/students/presentation/widgets/student_guardians_field.dart';
import 'package:nizom_crm_mobile/shared/forms/validate_form.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_choice_chips.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_date_picker_field.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_error_plate.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_select.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_sheet.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_sheet_frame.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_text_field.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_toast.dart';
import 'package:nizom_crm_mobile/shared/widgets/sheet_submit.dart';

/// "New student" and "Edit student" for the branch's staff: the name, the phone, the gender, the
/// birthday, the email and address, the parents, and on an edit the status. A new student gets a
/// login and a wallet; the login and password reach them by SMS.
class StudentFormSheet extends ConsumerStatefulWidget {
  const StudentFormSheet({super.key, this.student});

  /// The student to edit; `null` for a new one.
  final StudentProfileDetail? student;

  static Future<void> create(BuildContext context) =>
      showAppSheet<bool>(context, builder: (_) => const StudentFormSheet());

  static Future<void> edit(
    BuildContext context,
    StudentProfileDetail student,
  ) => showAppSheet<bool>(
    context,
    builder: (_) => StudentFormSheet(student: student),
  );

  @override
  ConsumerState<StudentFormSheet> createState() => _StudentFormSheetState();
}

class _StudentFormSheetState extends ConsumerState<StudentFormSheet>
    with SheetSubmit<StudentFormSheet> {
  final _formKey = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.student?.fullName);
  late final _phone = TextEditingController(text: widget.student?.phone);
  late final _email = TextEditingController(text: widget.student?.email);
  late final _address = TextEditingController(text: widget.student?.address);
  late Gender? _gender = widget.student?.gender;
  late DateTime? _birthday = widget.student?.birthday;
  late GroupStatus? _status = widget.student?.activeStatus;
  late final List<GuardianDraft> _guardians = [
    for (final guardian
        in widget.student?.guardians ?? const <StudentGuardian>[])
      GuardianDraft(
        phone: guardian.phoneNumber,
        relation: GuardianRelation.fromName(guardian.relation),
      ),
  ];

  /// The person pressed the button once: an empty gender now says it is missing.
  bool _tried = false;

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _email.dispose();
    _address.dispose();
    for (final draft in _guardians) {
      draft.dispose();
    }
    super.dispose();
  }

  /// Changes a field; taking the last refusal off the screen rebuilds the form.
  void _edit(VoidCallback change) {
    change();
    clearSubmitError();
  }

  void _removeGuardian(GuardianDraft draft) {
    _edit(() => _guardians.remove(draft));
    // After the frame: the row that used the text box is gone by then.
    WidgetsBinding.instance.addPostFrameCallback((_) => draft.dispose());
  }

  Future<void> _submit(int? centerId) async {
    setState(() => _tried = true);
    final valid = validateForm(_formKey);
    final gender = _gender;
    // An edit sends the whole form: without a status the server would reset it to "active".
    final statusMissing = widget.student != null && _status == null;
    if (!valid || gender == null || statusMissing) return;
    final form = StudentForm(
      fullName: _name.text,
      phone: _phone.text,
      gender: gender,
      birthday: _birthday,
      email: _email.text,
      address: _address.text,
      guardians: [for (final draft in _guardians) draft.toInput()],
      activeStatus: _status,
    );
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
    final isReadOnly = ref.watch(isReadOnlyProvider);
    final enabled = !submitting && !isReadOnly && !noBranch;
    final error = submitError;
    const gap = SizedBox(height: AppSpacing.s3);

    return AppSheetFrame(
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
            AppTextField(
              controller: _name,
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
              controller: _phone,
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
            AppChoiceChips<Gender>(
              label: l10n.fieldGender,
              options: [
                for (final gender in Gender.values)
                  AppSelectOption(value: gender, label: gender.label(l10n)),
              ],
              value: _gender,
              enabled: enabled,
              onChanged: (gender) => _edit(() => _gender = gender),
            ),
            if (_tried && _gender == null) ...[
              const SizedBox(height: AppSpacing.s1),
              Text(
                l10n.studentFormGenderMissing,
                style: Theme.of(context).textTheme.bodySmall
                    ?.copyWith(color: Theme.of(context).colorScheme.error),
              ),
            ],
            gap,
            AppDatePickerField.birthday(
              label: l10n.fieldBirthday,
              hint: l10n.fieldOptional,
              value: _birthday,
              enabled: enabled,
              onChanged: (day) => _edit(() => _birthday = day),
              onCleared: () => _edit(() => _birthday = null),
            ),
            gap,
            AppTextField(
              controller: _email,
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
              controller: _address,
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
              drafts: _guardians,
              enabled: enabled,
              onEdited: clearSubmitError,
              onAdd: () => _edit(() => _guardians.add(GuardianDraft())),
              onRemove: _removeGuardian,
              onRelation: (draft, relation) =>
                  _edit(() => draft.relation = relation),
            ),
            if (!isNew) ...[
              gap,
              AppChoiceChips<GroupStatus>(
                label: l10n.studentFormStatus,
                options: [
                  for (final status in GroupStatus.values)
                    AppSelectOption(value: status, label: status.label(l10n)),
                ],
                value: _status,
                enabled: enabled,
                onChanged: (status) => _edit(() => _status = status),
              ),
              if (_tried && _status == null) ...[
                const SizedBox(height: AppSpacing.s1),
                Text(
                  l10n.studentFormStatusMissing,
                  style: Theme.of(context).textTheme.bodySmall
                      ?.copyWith(color: Theme.of(context).colorScheme.error),
                ),
              ],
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
              label: isNew ? l10n.studentCreateSubmit : l10n.studentSaveSubmit,
              loading: submitting,
              locked: isReadOnly,
              onPressed: noBranch || submitting
                  ? null
                  : () => _submit(centerId),
            ),
          ],
        ),
      ),
    );
  }
}
