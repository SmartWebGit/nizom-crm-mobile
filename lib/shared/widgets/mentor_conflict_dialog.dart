import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/network/mentor_conflict.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';

import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';

/// "The teacher is busy at this time": the teacher already teaches another group in the same slot.
/// It is a warning, not a ban: on "Save anyway" the same request goes again with the confirmation,
/// and both lessons are paid. Returns `true` when the user chooses to save anyway.
///
/// [conflicts] are the clashing lessons from the answer (`data.mentorConflicts`). When the list is
/// empty the dialog shows the explanation and [details], the server's own list of the clashes
/// (the group routes send it only as text). [classroom]: the classroom is taken, not the teacher.
Future<bool> showMentorConflictDialog(
  BuildContext context, {
  required List<MentorConflict> conflicts,
  bool classroom = false,
  String? details,
}) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (dialogContext) {
      final l10n = dialogContext.l10n;
      return AlertDialog(
        // The server's list of clashes can be long.
        scrollable: true,
        title: Text(
          classroom ? l10n.classroomConflictTitle : l10n.mentorConflictTitle,
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              classroom
                  ? l10n.classroomConflictDescription
                  : l10n.mentorConflictDescription,
            ),
            if (details != null && details.trim().isNotEmpty) ...[
              const SizedBox(height: AppSpacing.s3),
              Text(
                details.trim(),
                style: Theme.of(dialogContext).textTheme.bodySmall?.copyWith(
                  color: Theme.of(dialogContext).colorScheme.onSurfaceVariant,
                ),
              ),
            ],
            for (final conflict in conflicts) ...[
              const SizedBox(height: AppSpacing.s3),
              _ConflictLine(conflict: conflict),
            ],
          ],
        ),
        actions: [
          AppButton(
            label: l10n.cancel,
            variant: AppButtonVariant.text,
            size: AppButtonSize.medium,
            expanded: false,
            onPressed: () => Navigator.of(dialogContext).pop(false),
          ),
          AppButton(
            label: l10n.mentorConflictConfirm,
            size: AppButtonSize.medium,
            expanded: false,
            onPressed: () => Navigator.of(dialogContext).pop(true),
          ),
        ],
      );
    },
  );
  return result ?? false;
}

/// One clashing lesson: its day and time on the first line, the other group on the second.
class _ConflictLine extends StatelessWidget {
  const _ConflictLine({required this.conflict});

  final MentorConflict conflict;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final time =
        '${formatTime(conflict.startTime)}–${formatTime(conflict.endTime)}';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '${formatDate(conflict.date)} · $time',
          style: theme.textTheme.bodyLarge,
        ),
        if (conflict.groupName.isNotEmpty)
          Text(
            conflict.groupName,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
      ],
    );
  }
}
