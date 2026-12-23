import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/auth/auth_controller.dart';
import 'package:nizom_crm_mobile/core/enums/lesson_status.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/network/api_exception_l10n.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/journal/domain/journal_day.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/providers/journal_day_provider.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/providers/journal_editable.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_icon_square.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_labeled_field.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_tile.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_toast.dart';

/// "Lesson status" in the lesson sheet: "Not held · set by itself when you mark the first student",
/// "Held", or "Ahead" for a lesson still to come; and "Mark by hand" / "Unmark" when the person may
/// (`canSetHeld`). The mark goes to the server at once, it is not part of the draft.
class JournalLessonStatusBlock extends ConsumerStatefulWidget {
  const JournalLessonStatusBlock({
    super.key,
    required this.groupId,
    required this.day,
  });

  final int groupId;
  final JournalDay day;

  @override
  ConsumerState<JournalLessonStatusBlock> createState() =>
      _JournalLessonStatusBlockState();
}

class _JournalLessonStatusBlockState
    extends ConsumerState<JournalLessonStatusBlock> {
  bool _busy = false;

  Future<void> _toggle() async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final day = widget.day;
    setState(() => _busy = true);
    try {
      await ref.read(journalActionsProvider).setHeld((
        groupId: widget.groupId,
        lessonId: day.lessonId,
      ), isHeld: day.status != LessonStatus.held);
    } on Object catch (error) {
      messenger.showError(errorMessage(l10n, error));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final day = widget.day;
    final held = day.status == LessonStatus.held;
    final canToggle = canSetJournalHeld(ref, day);
    final colors = context.appColors;
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    final String title;
    final String? subtitle;
    final TileState state;
    if (day.isInFuture) {
      title = l10n.journalLessonAhead;
      subtitle = null;
      state = TileState.normal;
    } else if (held) {
      title = l10n.journalLessonHeld;
      subtitle = null;
      state = TileState.selected;
    } else {
      title = l10n.journalNotHeld;
      // After the mentor's 7 days the marks no longer do it: only the staff can.
      subtitle = isDayHeldWindowClosed(ref.watch(currentRoleProvider), day)
          ? l10n.journalHeldWindowHint
          : l10n.journalHeldAutoHint;
      state = TileState.attention;
    }

    return AppLabeledField(
      label: l10n.journalLessonStatusTitle,
      child: AppTile.custom(
        state: state,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                AppIconSquare(
                  size: AppIconSquareSize.dense,
                  icon: held ? LucideIcons.check : LucideIcons.clock,
                  background: held ? colors.successFill : colors.disabledFill,
                  foreground: held ? colors.onSuccess : scheme.onSurface,
                ),
                const SizedBox(width: AppSpacing.s2h),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: textTheme.titleSmall),
                      if (subtitle != null)
                        Text(
                          subtitle,
                          style: textTheme.bodySmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
            if (canToggle) ...[
              const SizedBox(height: AppSpacing.s2),
              AppButton(
                label: held ? l10n.journalUnsetHeld : l10n.journalSetHeldByHand,
                variant: AppButtonVariant.outline,
                size: AppButtonSize.medium,
                loading: _busy,
                onPressed: _busy ? null : _toggle,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
