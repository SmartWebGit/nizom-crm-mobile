import 'package:flutter/foundation.dart';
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
import 'package:nizom_crm_mobile/features/mentors/domain/mentor_form.dart';
import 'package:nizom_crm_mobile/features/mentors/domain/mentor_profile.dart';
import 'package:nizom_crm_mobile/features/mentors/presentation/mentor_form_draft.dart';
import 'package:nizom_crm_mobile/features/mentors/presentation/providers/mentor_actions.dart';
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
import 'package:nizom_crm_mobile/shared/widgets/unsaved_sheet_guard.dart';

/// "New mentor" and "Edit mentor" for the branch's staff: the name, the phone, the gender, the
/// birthday, the email and address, the years of work, and on an edit the status. A new mentor
/// gets a login; the login and password reach them by SMS.
class MentorFormSheet extends ConsumerStatefulWidget {
  const MentorFormSheet({super.key, this.mentor});

  /// The mentor to edit; `null` for a new one.
  final MentorProfile? mentor;

  static Future<void> create(BuildContext context) => showAppSheet<bool>(
    context,
    guarded: true,
    builder: (_) => const MentorFormSheet(),
  );

  static Future<void> edit(BuildContext context, MentorProfile mentor) =>
      showAppSheet<bool>(
        context,
        guarded: true,
        builder: (_) => MentorFormSheet(mentor: mentor),
      );

  @override
  ConsumerState<MentorFormSheet> createState() => _MentorFormSheetState();
}

class _MentorFormSheetState extends ConsumerState<MentorFormSheet>
    with SheetSubmit<MentorFormSheet> {
  final _formKey = GlobalKey<FormState>();
  late final _draft = MentorFormDraft(widget.mentor);

  /// The person pressed the button once: an empty gender now says it is missing.
  bool _tried = false;

  /// What the form was opened with, to know whether closing it would lose anything.
  late final List<Object?> _opened;

  @override
  void initState() {
    super.initState();
    _opened = _draft.values;
  }

  @override
  void dispose() {
    _draft.dispose();
    super.dispose();
  }

  void _edit(VoidCallback change) {
    change();
    clearSubmitError();
  }

  Future<void> _submit(int? centerId) async {
    setState(() => _tried = true);
    final valid = validateForm(_formKey);
    final gender = _draft.gender;
    // An edit sends the whole form: without a status the server would reset it to "active".
    final statusMissing = widget.mentor != null && _draft.status == null;
    if (!valid || gender == null || statusMissing) return;
    final form = _draft.toForm(gender);
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final mentor = widget.mentor;
    final actions = ref.read(mentorActionsProvider);
    await submitAndClose(() async {
      if (mentor == null) {
        await actions.create(form, centerId: centerId);
        messenger.showSuccess(l10n.mentorCreated);
      } else {
        await actions.update(
          mentor.id,
          form,
          centerId: mentor.centerId ?? centerId!,
        );
        messenger.showSuccess(l10n.studentSaved);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final mentor = widget.mentor;
    final isNew = mentor == null;
    final centerId = ref.watch(effectiveCenterIdProvider);
    // An edit needs the teacher's own branch (the server replaces the whole record).
    final noBranch = (mentor?.centerId ?? centerId) == null;
    final isReadOnly = ref.watch(isReadOnlyProvider);
    final enabled = !submitting && !isReadOnly && !noBranch;
    final error = submitError;
    final theme = Theme.of(context);
    const gap = SizedBox(height: AppSpacing.s3);

    return UnsavedSheetGuard(
      isDirty: () => !submitting && !listEquals(_opened, _draft.values),
      child: AppSheetFrame(
        title: isNew ? l10n.mentorCreateTitle : l10n.mentorEditTitle,
        subtitle: isNew ? l10n.mentorCreateSubtitle : mentor.fullName,
        child: Form(
          key: _formKey,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (noBranch) ...[
                AppErrorPlate(message: l10n.mentorNoBranch),
                gap,
              ],
              AppTextField(
                controller: _draft.name,
                label: l10n.studentFormName,
                hint: l10n.mentorFormNameHint,
                enabled: enabled,
                textInputAction: TextInputAction.next,
                autofillHints: const [AutofillHints.name],
                inputFormatters: [
                  LengthLimitingTextInputFormatter(MentorFormRules.nameMax),
                ],
                onChanged: (_) => clearSubmitError(),
                validator: (value) => MentorFormRules.validName(value ?? '')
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
                validator: (value) => MentorFormRules.validPhone(value ?? '')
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
                value: _draft.gender,
                enabled: enabled,
                onChanged: (gender) => _edit(() => _draft.gender = gender),
              ),
              if (_tried && _draft.gender == null) ...[
                const SizedBox(height: AppSpacing.s1),
                Text(
                  l10n.studentFormGenderMissing,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.error,
                  ),
                ),
              ],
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
                controller: _draft.experience,
                label: l10n.mentorExperience,
                hint: l10n.mentorFormExperienceHint,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                enabled: enabled,
                textInputAction: TextInputAction.next,
                onChanged: (_) => clearSubmitError(),
                validator: (value) =>
                    MentorFormRules.validExperience(value ?? '')
                    ? null
                    : l10n.mentorFormExperienceInvalid,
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
                    MentorFormRules.validOptionalEmail(value ?? '')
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
                  LengthLimitingTextInputFormatter(MentorFormRules.addressMax),
                ],
                onChanged: (_) => clearSubmitError(),
              ),
              if (!isNew) ...[
                gap,
                AppChoiceChips<GroupStatus>(
                  label: l10n.studentFormStatus,
                  options: [
                    for (final status in GroupStatus.values)
                      AppSelectOption(value: status, label: status.label(l10n)),
                  ],
                  value: _draft.status,
                  enabled: enabled,
                  onChanged: (status) => _edit(() => _draft.status = status),
                ),
                if (_tried && _draft.status == null) ...[
                  const SizedBox(height: AppSpacing.s1),
                  Text(
                    l10n.studentFormStatusMissing,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.error,
                    ),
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
                        ? l10n.mentorCreateError
                        : l10n.mentorEditError,
                  ),
                ),
              ],
              const SizedBox(height: AppSpacing.s5),
              AppButton(
                label: isNew ? l10n.mentorCreateSubmit : l10n.studentSaveSubmit,
                loading: submitting,
                locked: isReadOnly,
                onPressed: noBranch || submitting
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
