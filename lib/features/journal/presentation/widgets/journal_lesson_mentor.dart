import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/widgets/journal_mentor_picker.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_labeled_field.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_tile.dart';
import 'package:nizom_crm_mobile/shared/widgets/initials_avatar.dart';

/// The teacher of the lesson: a picker for whoever may change it (with a note once it is changed),
/// else the teacher's name as a row.
class JournalLessonMentor extends StatelessWidget {
  const JournalLessonMentor({
    super.key,
    required this.canPick,
    required this.mentorId,
    required this.mentorName,
    required this.changed,
    required this.onChanged,
  });

  final bool canPick;
  final int? mentorId;

  /// The teacher of the lesson on the server; `null` for an old lesson without one.
  final String? mentorName;

  /// Another teacher is picked but not saved yet.
  final bool changed;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final mentorName = this.mentorName;
    if (canPick) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          JournalMentorPicker(value: mentorId, onChanged: onChanged),
          if (changed) ...[
            const SizedBox(height: AppSpacing.s1h),
            Text(
              l10n.journalMentorChangedHint,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ],
      );
    }
    if (mentorName == null) return const SizedBox.shrink();
    return AppLabeledField(
      label: l10n.journalLessonMentorLabel,
      child: AppTile(
        title: mentorName,
        leading: InitialsAvatar(name: mentorName, id: mentorId ?? 0),
      ),
    );
  }
}
