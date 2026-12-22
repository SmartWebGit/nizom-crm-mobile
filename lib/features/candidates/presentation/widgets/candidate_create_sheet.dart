import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/center/selected_center_provider.dart';
import 'package:nizom_crm_mobile/core/enums/preferred_time.dart';
import 'package:nizom_crm_mobile/core/enums/preferred_time_label.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/network/api_exception_l10n.dart';
import 'package:nizom_crm_mobile/core/subscription/subscription_provider.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/utils/phone.dart';
import 'package:nizom_crm_mobile/features/candidates/domain/candidate_form_rules.dart';
import 'package:nizom_crm_mobile/features/candidates/presentation/providers/candidate_actions.dart';
import 'package:nizom_crm_mobile/features/courses/domain/course_option.dart';
import 'package:nizom_crm_mobile/features/courses/presentation/providers/course_options_provider.dart';
import 'package:nizom_crm_mobile/shared/forms/validate_form.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_choice_chips.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_error_plate.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_select.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_sheet.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_sheet_frame.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_text_field.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_toast.dart';
import 'package:nizom_crm_mobile/shared/widgets/sheet_submit.dart';
import 'package:nizom_crm_mobile/shared/widgets/unsaved_sheet_guard.dart';

/// "New application" for someone who called or came in: the name, the phones, the age, and if
/// known the course, the part of the day and a note. It goes in as "New" for the branch the
/// person works in (a SuperAdmin's picked one).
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
  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _parentPhone = TextEditingController();
  final _age = TextEditingController();
  final _notes = TextEditingController();
  int? _courseId;
  PreferredTime? _time;

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _parentPhone.dispose();
    _age.dispose();
    _notes.dispose();
    super.dispose();
  }

  Future<void> _submit(int centerId) async {
    if (!validateForm(_formKey)) return;
    final age = CandidateFormRules.age(_age.text);
    if (age == null) return;
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    await submitAndClose(() async {
      await ref
          .read(candidateActionsProvider)
          .create(
            centerId: centerId,
            fullName: _name.text.trim(),
            phoneNumber: normalizePhone(_phone.text),
            parentPhoneNumber: normalizePhone(_parentPhone.text),
            age: age,
            courseId: _courseId,
            preferredTime: _time,
            notes: _notes.text.trim(),
          );
      messenger.showSuccess(l10n.candidateCreated);
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final centerId = ref.watch(effectiveCenterIdProvider);
    final isReadOnly = ref.watch(isReadOnlyProvider);
    final enabled = !submitting && !isReadOnly && centerId != null;
    final courses =
        ref.watch(courseOptionsProvider).value ?? const <CourseOption>[];
    final error = submitError;
    const gap = SizedBox(height: AppSpacing.s3);

    return UnsavedSheetGuard(
      isBusy: submitting,
      values: () => [
        _name.text,
        _phone.text,
        _parentPhone.text,
        _age.text,
        _notes.text,
        _courseId,
        _time,
      ],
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
              AppTextField(
                controller: _name,
                label: l10n.candidateFullName,
                enabled: enabled,
                textInputAction: TextInputAction.next,
                autofillHints: const [AutofillHints.name],
                inputFormatters: [
                  LengthLimitingTextInputFormatter(CandidateFormRules.nameMax),
                ],
                onChanged: (_) => clearSubmitError(),
                validator: (value) => CandidateFormRules.validName(value ?? '')
                    ? null
                    : l10n.candidateNameInvalid,
              ),
              gap,
              AppTextField(
                controller: _phone,
                label: l10n.candidatePhone,
                hint: '+992',
                prefixIcon: LucideIcons.phone,
                keyboardType: TextInputType.phone,
                enabled: enabled,
                textInputAction: TextInputAction.next,
                onChanged: (_) => clearSubmitError(),
                validator: (value) => CandidateFormRules.validPhone(value ?? '')
                    ? null
                    : l10n.candidatePhoneInvalid,
              ),
              gap,
              AppTextField(
                controller: _parentPhone,
                label: l10n.candidateParentPhone,
                hint: '+992',
                prefixIcon: LucideIcons.phone,
                keyboardType: TextInputType.phone,
                enabled: enabled,
                textInputAction: TextInputAction.next,
                onChanged: (_) => clearSubmitError(),
                validator: (value) =>
                    CandidateFormRules.validOptionalPhone(value ?? '')
                    ? null
                    : l10n.candidatePhoneInvalid,
              ),
              gap,
              AppTextField(
                controller: _age,
                label: l10n.candidateAge,
                keyboardType: TextInputType.number,
                enabled: enabled,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(3),
                ],
                onChanged: (_) => clearSubmitError(),
                validator: (value) =>
                    CandidateFormRules.age(value ?? '') == null
                    ? l10n.candidateAgeInvalid
                    : null,
              ),
              if (courses.isNotEmpty) ...[
                gap,
                AppSelect<int>(
                  label: l10n.candidateCourse,
                  labelAbove: true,
                  hint: l10n.notSpecified,
                  enabled: enabled,
                  options: [
                    for (final course in courses)
                      AppSelectOption(value: course.id, label: course.name),
                  ],
                  value: _courseId,
                  onChanged: (id) => setState(() => _courseId = id),
                ),
              ],
              gap,
              AppChoiceChips<PreferredTime>(
                label: l10n.candidatePreferredTime,
                options: [
                  for (final time in PreferredTime.values)
                    AppSelectOption(value: time, label: time.label(l10n)),
                ],
                value: _time,
                enabled: enabled,
                onChanged: (time) =>
                    setState(() => _time = time == _time ? null : time),
              ),
              gap,
              AppTextField(
                controller: _notes,
                label: l10n.candidateNotes,
                hint: l10n.candidateNotesHint,
                enabled: enabled,
                maxLines: 2,
                inputFormatters: [
                  LengthLimitingTextInputFormatter(CandidateFormRules.notesMax),
                ],
                onChanged: (_) => clearSubmitError(),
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
