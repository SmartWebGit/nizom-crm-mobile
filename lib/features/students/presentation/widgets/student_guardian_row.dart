import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/enums/guardian_relation.dart';
import 'package:nizom_crm_mobile/core/enums/guardian_relation_label.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/students/domain/student_form.dart';
import 'package:nizom_crm_mobile/features/students/presentation/guardian_draft.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_icon_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_select.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_text_field.dart';

/// One parent in the student form: the phone on its own line (a long number fits), and under it
/// who they are with "×" to take the parent off.
class StudentGuardianRow extends StatelessWidget {
  const StudentGuardianRow({
    super.key,
    required this.draft,
    required this.onRelation,
    required this.onRemove,
    required this.onEdited,
    this.enabled = true,
  });

  final GuardianDraft draft;
  final ValueChanged<GuardianRelation> onRelation;
  final VoidCallback onRemove;

  /// The phone was typed in: the form takes its last refusal off the screen.
  final VoidCallback onEdited;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppTextField(
          controller: draft.phone,
          label: l10n.studentFormGuardianPhone,
          hint: '+992',
          prefixIcon: LucideIcons.phone,
          keyboardType: TextInputType.phone,
          enabled: enabled,
          onChanged: (_) => onEdited(),
          validator: (value) => StudentFormRules.validPhone(value ?? '')
              ? null
              : l10n.studentFormPhoneInvalid,
        ),
        const SizedBox(height: AppSpacing.s2),
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: AppSelect<GuardianRelation>(
                label: l10n.studentFormGuardianRelation,
                labelAbove: true,
                enabled: enabled,
                options: [
                  for (final relation in GuardianRelation.values)
                    AppSelectOption(
                      value: relation,
                      label: relation.label(l10n),
                    ),
                ],
                value: draft.relation,
                onChanged: (relation) {
                  if (relation != null) onRelation(relation);
                },
              ),
            ),
            const SizedBox(width: AppSpacing.s2),
            AppIconButton(
              icon: LucideIcons.x,
              tooltip: l10n.studentFormGuardianRemove,
              onPressed: enabled ? onRemove : null,
            ),
          ],
        ),
      ],
    );
  }
}
