import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_text_field.dart';

/// The topic and the homework of a lesson, to edit. An empty topic says that it is needed.
class JournalLessonTexts extends StatelessWidget {
  const JournalLessonTexts({
    super.key,
    required this.topic,
    required this.homework,
    required this.onTopicChanged,
    required this.onHomeworkChanged,
  });

  final TextEditingController topic;
  final TextEditingController homework;
  final ValueChanged<String> onTopicChanged;
  final ValueChanged<String> onHomeworkChanged;

  /// The API takes up to 1000 characters in the topic and in the homework.
  static const int maxTextLength = 1000;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppTextField(
          controller: topic,
          label: l10n.journalTopic,
          hint: l10n.journalTopicHint,
          minLines: 1,
          maxLines: 3,
          textInputAction: TextInputAction.next,
          inputFormatters: [LengthLimitingTextInputFormatter(maxTextLength)],
          onChanged: onTopicChanged,
        ),
        if (topic.text.trim().isEmpty) ...[
          const SizedBox(height: AppSpacing.s1h),
          Text(
            l10n.journalTopicRequired,
            style: Theme.of(context).textTheme.bodySmall
                ?.copyWith(color: context.appColors.warningText),
          ),
        ],
        const SizedBox(height: AppSpacing.s3),
        AppTextField(
          controller: homework,
          label: l10n.journalHomework,
          hint: l10n.journalHomeworkHint,
          minLines: 3,
          maxLines: 6,
          keyboardType: TextInputType.multiline,
          inputFormatters: [LengthLimitingTextInputFormatter(maxTextLength)],
          onChanged: onHomeworkChanged,
        ),
      ],
    );
  }
}
