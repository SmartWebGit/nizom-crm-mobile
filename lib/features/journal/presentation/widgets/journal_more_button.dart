import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nizom_crm_mobile/core/auth/auth_controller.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/permissions/app_action.dart';
import 'package:nizom_crm_mobile/core/permissions/permissions.dart';
import 'package:nizom_crm_mobile/core/subscription/subscription_provider.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/journal/domain/journal_view.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/providers/journal_months_provider.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/providers/journal_navigation_provider.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/widgets/journal_add_lesson_sheet.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/widgets/journal_held_sheet.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/widgets/journal_lesson_strip.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/widgets/journal_month_bar.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_icon_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_menu.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_sheet.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_sheet_frame.dart';

enum _JournalAction { pickLesson, addLesson, markHeld }

/// "⋯" on the right of the journal's app bar: the actions that are not about one lesson. Pick a
/// lesson of any month (day view), add an extra lesson, mark several past lessons as held. The last
/// two only for a person who may edit the journal while the center's subscription is active.
class JournalMoreButton extends ConsumerWidget {
  const JournalMoreButton({super.key, required this.groupId});

  final int groupId;

  Future<void> _open(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final isDay = ref.read(journalNavProvider(groupId)).view == JournalView.day;
    final canEdit =
        can(ref.read(currentRoleProvider), AppAction.journalEdit) &&
        !ref.read(isReadOnlyProvider);
    final month = ref.read(journalActiveMonthProvider(groupId)).valueOrNull;

    final action = await showAppMenu<_JournalAction>(
      context,
      items: [
        if (isDay)
          AppMenuItem(
            value: _JournalAction.pickLesson,
            label: l10n.journalPickLesson,
            icon: Icons.calendar_month_outlined,
          ),
        if (canEdit)
          AppMenuItem(
            value: _JournalAction.addLesson,
            label: l10n.journalAddLessonButton,
            icon: Icons.add_rounded,
          ),
        if (canEdit && month != null)
          AppMenuItem(
            value: _JournalAction.markHeld,
            label: l10n.journalMarkHeldButton,
            icon: Icons.done_all_rounded,
          ),
      ],
    );
    if (action == null || !context.mounted) return;

    switch (action) {
      case _JournalAction.pickLesson:
        await _JournalPickLessonSheet.show(context, groupId: groupId);
      case _JournalAction.addLesson:
        await JournalAddLessonSheet.show(context, groupId: groupId);
      case _JournalAction.markHeld:
        if (month != null) {
          await JournalHeldSheet.show(context, groupId: groupId, month: month);
        }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Padding(
      padding: const EdgeInsetsDirectional.only(end: AppSpacing.screenH),
      child: Builder(
        // The menu hangs from the button itself, so it needs the button's own context.
        builder: (buttonContext) => AppIconButton(
          icon: Icons.more_horiz_rounded,
          tooltip: context.l10n.journalMoreActions,
          onPressed: () => _open(buttonContext, ref),
        ),
      ),
    );
  }
}

/// The month bar and the strip of its lesson days, in a sheet: the way to any lesson that the
/// `‹ ›` steps would take long to reach.
class _JournalPickLessonSheet extends StatelessWidget {
  const _JournalPickLessonSheet({required this.groupId});

  final int groupId;

  static Future<void> show(BuildContext context, {required int groupId}) {
    return showAppSheet<void>(
      context,
      builder: (_) => _JournalPickLessonSheet(groupId: groupId),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AppSheetFrame(
      title: context.l10n.journalPickLesson,
      gap: AppSpacing.s2,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          JournalMonthBar(groupId: groupId),
          const SizedBox(height: AppSpacing.s2),
          JournalLessonStrip(
            groupId: groupId,
            onPicked: () => Navigator.of(context).pop(),
          ),
        ],
      ),
    );
  }
}
