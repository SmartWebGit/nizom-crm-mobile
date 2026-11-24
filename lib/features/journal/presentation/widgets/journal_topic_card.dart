import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:nizom_crm_mobile/core/enums/lesson_type_label.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/journal/domain/journal_day.dart';
import 'package:nizom_crm_mobile/features/journal/domain/lesson_type.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_card.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_text_field.dart';
import 'package:nizom_crm_mobile/shared/widgets/status_badge.dart';

/// Topic and homework of the lesson. Two fields (label above) when the person may edit, plain
/// text otherwise. Give it a key by lesson, so another lesson starts with its own text.
class JournalTopicCard extends StatefulWidget {
  const JournalTopicCard({
    super.key,
    required this.day,
    required this.editable,
    required this.onTopicChanged,
    required this.onHomeworkChanged,
  });

  final JournalDay day;
  final bool editable;
  final ValueChanged<String> onTopicChanged;
  final ValueChanged<String> onHomeworkChanged;

  /// The API takes up to 1000 characters in each of the two fields.
  static const int maxLength = 1000;

  @override
  State<JournalTopicCard> createState() => _JournalTopicCardState();
}

class _JournalTopicCardState extends State<JournalTopicCard> {
  late final TextEditingController _topic = TextEditingController(
    text: widget.day.topic ?? '',
  );
  late final TextEditingController _homework = TextEditingController(
    text: widget.day.homework ?? '',
  );

  @override
  void dispose() {
    _topic.dispose();
    _homework.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final day = widget.day;
    final mentor = day.mentorName;
    final lengthLimit = [
      LengthLimitingTextInputFormatter(JournalTopicCard.maxLength),
    ];

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (widget.editable) ...[
            AppTextField(
              controller: _topic,
              label: l10n.journalTopic,
              hint: l10n.journalTopicHint,
              labelAbove: true,
              // A long topic wraps; the Enter key still moves on to the next field.
              keyboardType: TextInputType.text,
              maxLines: 3,
              textInputAction: TextInputAction.next,
              inputFormatters: lengthLimit,
              onChanged: widget.onTopicChanged,
            ),
            const SizedBox(height: AppSpacing.s3),
            AppTextField(
              controller: _homework,
              label: l10n.journalHomework,
              hint: l10n.journalHomeworkHint,
              labelAbove: true,
              keyboardType: TextInputType.text,
              minLines: 2,
              maxLines: 5,
              textInputAction: TextInputAction.done,
              inputFormatters: lengthLimit,
              onChanged: widget.onHomeworkChanged,
            ),
          ] else ...[
            _ReadOnlyValue(label: l10n.journalTopic, value: day.topic),
            const SizedBox(height: AppSpacing.s3),
            _ReadOnlyValue(label: l10n.journalHomework, value: day.homework),
          ],
          if (mentor != null || day.type != LessonType.regular) ...[
            const SizedBox(height: AppSpacing.s3),
            Wrap(
              spacing: AppSpacing.s2,
              runSpacing: AppSpacing.s2,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                if (day.type != LessonType.regular)
                  StatusBadge(label: day.type.label(l10n)),
                if (mentor != null)
                  Text(
                    l10n.journalTeacher(mentor),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

/// A caption over a value, for the read-only card. An empty value reads "Not specified".
class _ReadOnlyValue extends StatelessWidget {
  const _ReadOnlyValue({required this.label, required this.value});

  final String label;
  final String? value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: theme.textTheme.bodySmall?.copyWith(
            color: scheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: AppSpacing.s1),
        Text(
          value ?? context.l10n.notSpecified,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: value == null ? scheme.onSurfaceVariant : null,
          ),
        ),
      ],
    );
  }
}
