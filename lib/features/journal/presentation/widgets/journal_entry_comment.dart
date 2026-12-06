import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/enums/comment_category.dart';
import 'package:nizom_crm_mobile/core/enums/comment_category_label.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_choice_chips.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_select.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_text_field.dart';

/// The comment of a cell, and its category once there is a comment or a category already.
class JournalEntryComment extends StatelessWidget {
  const JournalEntryComment({
    super.key,
    required this.controller,
    required this.enabled,
    required this.category,
    required this.onTextChanged,
    required this.onCategoryChanged,
  });

  final TextEditingController controller;
  final bool enabled;
  final CommentCategory? category;
  final ValueChanged<String> onTextChanged;
  final ValueChanged<CommentCategory?> onCategoryChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final showCategory = controller.text.trim().isNotEmpty || category != null;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppTextField(
          controller: controller,
          label: l10n.journalCommentStudentHint,
          labelAbove: false,
          enabled: enabled,
          minLines: 1,
          maxLines: 5,
          onChanged: onTextChanged,
        ),
        if (showCategory) ...[
          const SizedBox(height: AppSpacing.s3),
          AppChoiceChips<CommentCategory>(
            label: l10n.journalEntryCategory,
            enabled: enabled,
            value: category,
            options: [
              for (final category in CommentCategory.values)
                AppSelectOption(value: category, label: category.label(l10n)),
            ],
            onChanged: onCategoryChanged,
          ),
        ],
      ],
    );
  }
}
