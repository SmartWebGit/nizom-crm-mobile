import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/enums/knowledge_level.dart';
import 'package:nizom_crm_mobile/core/enums/knowledge_level_label.dart';
import 'package:nizom_crm_mobile/core/enums/preferred_time.dart';
import 'package:nizom_crm_mobile/core/enums/preferred_time_label.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/candidates/domain/candidate_form_rules.dart';
import 'package:nizom_crm_mobile/features/candidates/presentation/candidate_form_draft.dart';
import 'package:nizom_crm_mobile/features/courses/domain/course_option.dart';
import 'package:nizom_crm_mobile/features/courses/presentation/providers/course_options_provider.dart';
import 'package:nizom_crm_mobile/features/people/presentation/widgets/required_chips_field.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_select.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_text_field.dart';

/// The fields of a new application, in the order a call goes: who, how to reach them, what they
/// want and when, where they heard of the centre. They write into [draft] and tell the sheet with
/// [onEdited].
class CandidateFormFields extends ConsumerWidget {
  const CandidateFormFields({
    super.key,
    required this.draft,
    required this.enabled,
    required this.tried,
    required this.onEdited,
  });

  final CandidateFormDraft draft;
  final bool enabled;

  /// The button was pressed once: an empty pick now says it is missing.
  final bool tried;

  /// The sheet rebuilds and takes the last refusal off the screen.
  final VoidCallback onEdited;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final courses =
        ref.watch(courseOptionsProvider).value ?? const <CourseOption>[];
    const gap = SizedBox(height: AppSpacing.s3);

    Widget phone(
      TextEditingController controller, {
      required String label,
      required bool Function(String text) isValid,
    }) => AppTextField(
      controller: controller,
      label: label,
      hint: '+992',
      prefixIcon: LucideIcons.phone,
      keyboardType: TextInputType.phone,
      enabled: enabled,
      textInputAction: TextInputAction.next,
      onChanged: (_) => onEdited(),
      validator: (value) =>
          isValid(value ?? '') ? null : l10n.candidatePhoneInvalid,
    );

    Widget text(
      TextEditingController controller, {
      required String label,
      required String hint,
      required int max,
      int maxLines = 1,
    }) => AppTextField(
      controller: controller,
      label: label,
      hint: hint,
      enabled: enabled,
      maxLines: maxLines,
      textInputAction: maxLines == 1 ? TextInputAction.next : null,
      inputFormatters: [LengthLimitingTextInputFormatter(max)],
      onChanged: (_) => onEdited(),
    );

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppTextField(
          controller: draft.name,
          label: l10n.candidateFullName,
          enabled: enabled,
          textInputAction: TextInputAction.next,
          autofillHints: const [AutofillHints.name],
          inputFormatters: [
            LengthLimitingTextInputFormatter(CandidateFormRules.nameMax),
          ],
          onChanged: (_) => onEdited(),
          validator: (value) => CandidateFormRules.validName(value ?? '')
              ? null
              : l10n.candidateNameInvalid,
        ),
        gap,
        phone(
          draft.phone,
          label: l10n.candidatePhone,
          isValid: CandidateFormRules.validPhone,
        ),
        gap,
        phone(
          draft.parentPhone,
          label: l10n.candidateParentPhone,
          isValid: CandidateFormRules.validOptionalPhone,
        ),
        gap,
        AppTextField(
          controller: draft.age,
          label: l10n.candidateAge,
          keyboardType: TextInputType.number,
          enabled: enabled,
          inputFormatters: [
            FilteringTextInputFormatter.digitsOnly,
            LengthLimitingTextInputFormatter(3),
          ],
          onChanged: (_) => onEdited(),
          validator: (value) => CandidateFormRules.age(value ?? '') == null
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
            value: draft.courseId,
            onChanged: (id) {
              draft.courseId = id;
              onEdited();
            },
          ),
        ],
        gap,
        RequiredChipsField<KnowledgeLevel>(
          label: l10n.candidateLevel,
          options: [
            for (final level in KnowledgeLevel.values)
              AppSelectOption(value: level, label: level.label(l10n)),
          ],
          value: draft.knowledgeLevel,
          enabled: enabled,
          onChanged: (level) {
            draft.knowledgeLevel = level;
            onEdited();
          },
          missing: tried && draft.knowledgeLevel == null,
          missingText: l10n.candidateLevelMissing,
        ),
        gap,
        RequiredChipsField<PreferredTime>(
          label: l10n.candidatePreferredTime,
          options: [
            for (final time in PreferredTime.values)
              AppSelectOption(value: time, label: time.label(l10n)),
          ],
          value: draft.preferredTime,
          enabled: enabled,
          onChanged: (time) {
            draft.preferredTime = time;
            onEdited();
          },
          missing: tried && draft.preferredTime == null,
          missingText: l10n.candidateTimeMissing,
        ),
        gap,
        text(
          draft.lessonTime,
          label: l10n.candidateLessonTime,
          hint: l10n.candidateLessonTimeHint,
          max: CandidateFormRules.lessonTimeMax,
        ),
        gap,
        text(
          draft.howFoundUs,
          label: l10n.candidateHowFound,
          hint: l10n.candidateHowFoundHint,
          max: CandidateFormRules.howFoundMax,
        ),
        gap,
        text(
          draft.notes,
          label: l10n.candidateNotes,
          hint: l10n.candidateNotesHint,
          max: CandidateFormRules.notesMax,
          maxLines: 2,
        ),
      ],
    );
  }
}
