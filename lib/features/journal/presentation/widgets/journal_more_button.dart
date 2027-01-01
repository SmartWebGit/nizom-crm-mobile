import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/auth/auth_controller.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/permissions/app_action.dart';
import 'package:nizom_crm_mobile/core/permissions/permissions.dart';
import 'package:nizom_crm_mobile/core/subscription/subscription_provider.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/audit/presentation/audit_history_menu_item.dart';
import 'package:nizom_crm_mobile/features/audit/presentation/widgets/audit_history_sheet.dart';
import 'package:nizom_crm_mobile/features/journal/domain/journal_view.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/providers/journal_lessons_provider.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/providers/journal_navigation_provider.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/providers/journal_periods_provider.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/widgets/journal_add_lesson_sheet.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/widgets/journal_export_sheet.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/widgets/journal_held_sheet.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/widgets/journal_open_cell.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/widgets/journal_pick_lesson_sheet.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_icon_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_menu.dart';

enum _JournalAction { pickLesson, addLesson, markHeld, export, history }

/// "⋯" on the right of the journal's app bar: the actions that are not about one lesson. Pick a
/// lesson of any month (day view), add an extra lesson, mark several past lessons as held. The last
/// two only for a person who may edit the journal while the center's subscription is active. Manager
/// and SuperAdmin also see what was changed in the lesson on screen.
class JournalMoreButton extends ConsumerWidget {
  const JournalMoreButton({super.key, required this.groupId});

  final int groupId;

  Future<void> _open(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final isDay = ref.read(journalNavProvider(groupId)).view == JournalView.day;
    final canEdit =
        can(ref.read(currentRoleProvider), AppAction.journalEdit) &&
        !ref.read(isReadOnlyProvider);
    final period = ref.read(journalActivePeriodProvider(groupId)).value;
    // Export is reading, not changing: the same people who see the journal (not a student), also
    // while the subscription is paused. The roles are those of journalEdit (export.md).
    final canExport = can(ref.read(currentRoleProvider), AppAction.journalEdit);
    final lesson = canViewAuditHistory(ref.read(currentRoleProvider))
        ? ref.read(journalActiveLessonProvider(groupId)).value
        : null;

    final action = await showAppMenu<_JournalAction>(
      context,
      items: [
        if (isDay)
          AppMenuItem(
            value: _JournalAction.pickLesson,
            label: l10n.journalPickLesson,
            icon: LucideIcons.calendarDays,
          ),
        if (canEdit)
          AppMenuItem(
            value: _JournalAction.addLesson,
            label: l10n.journalAddLessonButton,
            icon: LucideIcons.plus,
          ),
        if (canEdit && period != null)
          AppMenuItem(
            value: _JournalAction.markHeld,
            label: l10n.journalMarkHeldButton,
            icon: LucideIcons.checkCheck,
          ),
        if (canExport && period != null)
          AppMenuItem(
            value: _JournalAction.export,
            label: l10n.journalExportTitle,
            icon: LucideIcons.download,
          ),
        if (isDay && lesson != null)
          AppMenuItem(
            value: _JournalAction.history,
            label: l10n.journalLessonHistory,
            icon: LucideIcons.history,
          ),
      ],
    );
    if (action == null || !context.mounted) return;

    switch (action) {
      case _JournalAction.pickLesson:
        await JournalPickLessonSheet.show(context, groupId: groupId);
      case _JournalAction.addLesson:
        await JournalAddLessonSheet.show(context, groupId: groupId);
      case _JournalAction.markHeld:
        if (period != null) {
          await JournalHeldSheet.show(
            context,
            groupId: groupId,
            period: period,
          );
        }
      case _JournalAction.export:
        if (period != null) {
          await JournalExportSheet.show(
            context,
            groupId: groupId,
            period: period,
          );
        }
      case _JournalAction.history:
        if (lesson != null) {
          await AuditHistorySheet.show(
            context,
            entityType: 'Lesson',
            entityId: lesson.id,
            title: journalLessonDay(l10n, lesson),
          );
        }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDay =
        ref.watch(journalNavProvider(groupId).select((s) => s.view)) ==
        JournalView.day;
    final canExport = can(
      ref.watch(currentRoleProvider),
      AppAction.journalEdit,
    );
    final period = ref.watch(journalActivePeriodProvider(groupId)).value;
    final hasItems =
        isDay ||
        (canExport && (period != null || !ref.watch(isReadOnlyProvider)));
    if (!hasItems) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsetsDirectional.only(end: AppSpacing.screenH),
      child: Builder(
        // The menu hangs from the button itself, so it needs the button's own context.
        builder: (buttonContext) => AppIconButton(
          icon: LucideIcons.ellipsis,
          tooltip: context.l10n.journalMoreActions,
          onPressed: () => _open(buttonContext, ref),
        ),
      ),
    );
  }
}
