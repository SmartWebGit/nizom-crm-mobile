import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/enums/guardian_relation.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/students/domain/student_form.dart';
import 'package:nizom_crm_mobile/features/students/presentation/guardian_draft.dart';
import 'package:nizom_crm_mobile/features/students/presentation/widgets/student_guardian_row.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_labeled_field.dart';

/// "Parents" of the student form: each parent's phone and who they are, "Add a parent" under
/// them (up to [StudentFormRules.maxGuardians]). The list itself belongs to the form.
class StudentGuardiansField extends StatelessWidget {
  const StudentGuardiansField({
    super.key,
    required this.drafts,
    required this.onAdd,
    required this.onRemove,
    required this.onRelation,
    required this.onEdited,
    this.enabled = true,
  });

  final List<GuardianDraft> drafts;
  final VoidCallback onAdd;
  final ValueChanged<GuardianDraft> onRemove;
  final void Function(GuardianDraft draft, GuardianRelation relation)
  onRelation;
  final VoidCallback onEdited;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AppLabeledField(
      label: l10n.studentFormGuardians,
      enabled: enabled,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (i, draft) in drafts.indexed) ...[
            if (i > 0) const SizedBox(height: AppSpacing.s4),
            StudentGuardianRow(
              key: ObjectKey(draft),
              draft: draft,
              enabled: enabled,
              onEdited: onEdited,
              onRemove: () => onRemove(draft),
              onRelation: (relation) => onRelation(draft, relation),
            ),
          ],
          if (drafts.length < StudentFormRules.maxGuardians) ...[
            if (drafts.isNotEmpty) const SizedBox(height: AppSpacing.s3),
            AppButton(
              label: l10n.studentFormGuardianAdd,
              icon: LucideIcons.plus,
              variant: AppButtonVariant.outline,
              size: AppButtonSize.medium,
              onPressed: enabled ? onAdd : null,
            ),
          ],
        ],
      ),
    );
  }
}
