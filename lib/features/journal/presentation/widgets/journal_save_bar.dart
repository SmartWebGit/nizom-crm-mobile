import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/journal/domain/journal_counts.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/providers/journal_day_provider.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/providers/journal_draft_provider.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/providers/journal_editable.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/providers/journal_lessons_provider.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/widgets/journal_save.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_reveal.dart';

/// The panel pinned to the bottom of the day (DESIGN.md, "Журнал · день"): a dot and "4 changes ·
/// not saved" on the left, "Save" on the right. While the changes wait for a connection it reads
/// "Queued · 9 of 12" and the button is off. Slides in smoothly on the first edit and collapses
/// away once saved or when switching away from the day view.
class JournalSaveBar extends ConsumerWidget {
  const JournalSaveBar({super.key, required this.groupId, this.visible = true});

  final int groupId;
  final bool visible;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    Widget? bar;
    if (visible) {
      final lesson = ref.watch(journalActiveLessonProvider(groupId)).value;
      if (lesson != null) {
        final key = (groupId: groupId, lessonId: lesson.id);
        final day = ref.watch(journalDayProvider(key)).value;
        if (day != null && isJournalEditable(ref, day)) {
          final draft = ref.watch(journalDraftProvider(key));
          if (draft.isDirty || draft.queued || draft.saving) {
            final l10n = context.l10n;
            final theme = Theme.of(context);
            final scheme = theme.colorScheme;
            final colors = context.appColors;
            final counts = JournalCounts.of(
              day.students.where((s) => s.hasEntry).map(draft.attendanceOf),
            );
            final text = draft.queued
                ? l10n.journalSaveQueued(counts.marked, counts.total)
                : l10n.journalChanges(draft.changeCount);
            final dot = draft.queued
                ? colors.soft(AppTone.info).foreground
                : colors.warningFill;

            bar = DecoratedBox(
              key: const ValueKey('save-bar'),
              decoration: BoxDecoration(
                color: scheme.surfaceContainer,
                border: Border(
                  top: BorderSide(
                    color: scheme.outlineVariant,
                    width: AppSizes.border,
                  ),
                ),
              ),
              child: SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.screenH,
                    vertical: AppSpacing.s2h,
                  ),
                  child: Row(
                    children: [
                      ExcludeSemantics(
                        child: SizedBox.square(
                          dimension: AppSpacing.s2,
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              color: dot,
                              shape: BoxShape.circle,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.s2),
                      // "4 changes" over "not saved": the two halves of one string.
                      Expanded(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            for (final (index, line)
                                in text.split(' · ').indexed)
                              Text(
                                line,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: index == 0
                                    ? theme.textTheme.titleSmall
                                    : theme.textTheme.bodySmall?.copyWith(
                                        color: scheme.onSurfaceVariant,
                                      ),
                              ),
                          ],
                        ),
                      ),
                      const SizedBox(width: AppSpacing.s3),
                      AppButton(
                        label: l10n.journalEntrySave,
                        icon: LucideIcons.check,
                        size: AppButtonSize.medium,
                        expanded: false,
                        loading: draft.saving,
                        onPressed: draft.isDirty
                            ? () => saveJournalDraft(context, ref, key)
                            : null,
                      ),
                    ],
                  ),
                ),
              ),
            );
          }
        }
      }
    }

    return AppReveal(child: bar);
  }
}
