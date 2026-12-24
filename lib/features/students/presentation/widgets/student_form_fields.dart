import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/enums/gender.dart';
import 'package:nizom_crm_mobile/core/enums/gender_label.dart';
import 'package:nizom_crm_mobile/core/enums/group_status.dart';
import 'package:nizom_crm_mobile/core/enums/group_status_label.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/people/presentation/widgets/required_chips_field.dart';
import 'package:nizom_crm_mobile/features/students/domain/student_form.dart';
import 'package:nizom_crm_mobile/features/students/presentation/guardian_draft.dart';
import 'package:nizom_crm_mobile/features/students/presentation/student_form_draft.dart';
import 'package:nizom_crm_mobile/features/students/presentation/widgets/student_guardians_field.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_date_picker_field.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_select.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_text_field.dart';

/// The fields of a student: the name, the phone, the gender, the birthday, the email and address,
/// the parents, and on an edit the status. They write into [draft] and tell the sheet with
/// [onEdited].
class StudentFormFields extends StatelessWidget {
  const StudentFormFields({
    super.key,
    required this.draft,
    required this.isNew,
    required this.enabled,
    required this.tried,
    required this.onEdited,
  });

  final StudentFormDraft draft;
  final bool isNew;
  final bool enabled;

  /// The button was pressed once: an empty pick now says it is missing.
  final bool tried;

  /// The sheet rebuilds and takes the last refusal off the screen.
  final VoidCallback onEdited;

  /// Changes a field that is not a text box.
  void _edit(VoidCallback change) {
    change();
    onEdited();
  }

  void _removeGuardian(GuardianDraft guardian) {
    _edit(() => draft.guardians.remove(guardian));
    // After the frame: the row that used the text box is gone by then.
    WidgetsBinding.instance.addPostFrameCallback((_) => guardian.dispose());
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    const gap = SizedBox(height: AppSpacing.s3);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppTextField(
          controller: draft.name,
          label: l10n.studentFormName,
          hint: l10n.studentFormNameHint,
          enabled: enabled,
          textInputAction: TextInputAction.next,
          autofillHints: const [AutofillHints.name],
          inputFormatters: [
            LengthLimitingTextInputFormatter(StudentFormRules.nameMax),
          ],
          onChanged: (_) => onEdited(),
          validator: (value) => StudentFormRules.validName(value ?? '')
              ? null
              : l10n.studentFormNameInvalid,
        ),
        gap,
        AppTextField(
          controller: draft.phone,
          label: l10n.fieldPhone,
          hint: '+992',
          prefixIcon: LucideIcons.phone,
          keyboardType: TextInputType.phone,
          enabled: enabled,
          textInputAction: TextInputAction.next,
          onChanged: (_) => onEdited(),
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
          value: draft.gender,
          enabled: enabled,
          onChanged: (gender) => _edit(() => draft.gender = gender),
          missing: tried && draft.gender == null,
          missingText: l10n.studentFormGenderMissing,
        ),
        gap,
        AppDatePickerField.birthday(
          label: l10n.fieldBirthday,
          hint: l10n.fieldOptional,
          value: draft.birthday,
          enabled: enabled,
          onChanged: (day) => _edit(() => draft.birthday = day),
          onCleared: () => _edit(() => draft.birthday = null),
        ),
        gap,
        AppTextField(
          controller: draft.email,
          label: l10n.fieldEmail,
          hint: l10n.fieldOptional,
          keyboardType: TextInputType.emailAddress,
          enabled: enabled,
          textInputAction: TextInputAction.next,
          onChanged: (_) => onEdited(),
          validator: (value) => StudentFormRules.validOptionalEmail(value ?? '')
              ? null
              : l10n.studentFormEmailInvalid,
        ),
        gap,
        AppTextField(
          controller: draft.address,
          label: l10n.fieldAddress,
          hint: l10n.fieldOptional,
          enabled: enabled,
          inputFormatters: [
            LengthLimitingTextInputFormatter(StudentFormRules.addressMax),
          ],
          onChanged: (_) => onEdited(),
        ),
        gap,
        StudentGuardiansField(
          drafts: draft.guardians,
          enabled: enabled,
          onEdited: onEdited,
          onAdd: () => _edit(() => draft.guardians.add(GuardianDraft())),
          onRemove: _removeGuardian,
          onRelation: (guardian, relation) =>
              _edit(() => guardian.relation = relation),
        ),
        if (!isNew) ...[
          gap,
          RequiredChipsField<GroupStatus>(
            label: l10n.studentFormStatus,
            options: [
              for (final status in GroupStatus.values)
                AppSelectOption(value: status, label: status.label(l10n)),
            ],
            value: draft.status,
            enabled: enabled,
            onChanged: (status) => _edit(() => draft.status = status),
            missing: tried && draft.status == null,
            missingText: l10n.studentFormStatusMissing,
          ),
        ],
      ],
    );
  }
}
