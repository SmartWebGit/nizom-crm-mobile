import 'package:flutter/material.dart';
import 'package:nizom_crm_mobile/core/enums/lesson_type_label.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/journal/domain/journal_day.dart';
import 'package:nizom_crm_mobile/features/journal/domain/lesson_type.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_card.dart';
import 'package:nizom_crm_mobile/shared/widgets/status_badge.dart';

import 'journal_text_sheet.dart';

/// Topic and homework of the lesson as two rows: a caption over the text ("Not specified" when
/// empty). When the person may edit, a tap on a row opens a bottom sheet with the field
/// ([JournalTextSheet]), so no keyboard is open on the day screen by default. Otherwise the rows
/// are plain text.
///
/// [topic] and [homework] are what to show now: the draft text when the mentor changed it, else
/// the text from the server. The card keeps no text of its own.
class JournalTopicCard extends StatelessWidget {
  const JournalTopicCard({
    super.key,
    required this.day,
    required this.topic,
    required this.homework,
    required this.editable,
    required this.onTopicChanged,
    required this.onHomeworkChanged,
  });

  final JournalDay day;
  final String? topic;
  final String? homework;
  final bool editable;
  final ValueChanged<String> onTopicChanged;
  final ValueChanged<String> onHomeworkChanged;

  /// The API takes up to 1000 characters in each of the two fields.
  static const int maxLength = 1000;

  Future<void> _edit(
    BuildContext context, {
    required String label,
    required String? hint,
    required String? value,
    required ValueChanged<String> onChanged,
  }) async {
    final text = await JournalTextSheet.show(
      context,
      label: label,
      hint: hint,
      initial: value ?? '',
      maxLength: maxLength,
    );
    if (text != null && text != (value ?? '')) onChanged(text);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final mentor = day.mentorName;

    return AppCard(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _TextRow(
            label: l10n.journalTopic,
            value: topic,
            onTap: editable
                ? () => _edit(
                    context,
                    label: l10n.journalTopic,
                    hint: l10n.journalTopicHint,
                    value: topic,
                    onChanged: onTopicChanged,
                  )
                : null,
          ),
          const Divider(height: 1),
          _TextRow(
            label: l10n.journalHomework,
            value: homework,
            onTap: editable
                ? () => _edit(
                    context,
                    label: l10n.journalHomework,
                    hint: l10n.journalHomeworkHint,
                    value: homework,
                    onChanged: onHomeworkChanged,
                  )
                : null,
          ),
          if (mentor != null || day.type != LessonType.regular) ...[
            const Divider(height: 1),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.s4),
              child: Wrap(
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
            ),
          ],
        ],
      ),
    );
  }
}

/// A caption over a value. With [onTap] the row opens the editor and shows a pencil (a row that
/// can be tapped always says so); without it the row is plain text.
class _TextRow extends StatelessWidget {
  const _TextRow({required this.label, required this.value, this.onTap});

  final String label;
  final String? value;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final text = value?.trim() ?? '';
    final empty = text.isEmpty;

    return InkWell(
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: AppSizes.minTouch),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.s4),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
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
                      empty ? context.l10n.notSpecified : text,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: empty ? scheme.onSurfaceVariant : null,
                      ),
                    ),
                  ],
                ),
              ),
              if (onTap != null) ...[
                const SizedBox(width: AppSpacing.s3),
                Icon(Icons.edit_outlined, color: scheme.onSurfaceVariant),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
