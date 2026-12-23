import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/auth/auth_controller.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/permissions/app_action.dart';
import 'package:nizom_crm_mobile/core/permissions/permissions.dart';
import 'package:nizom_crm_mobile/core/subscription/subscription_provider.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/providers/journal_lessons_provider.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/providers/journal_periods_provider.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/widgets/journal_held_sheet.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_icon_button.dart';

/// The calendar button on the right of the month view: a red counter of past lessons of the month
/// (the lesson block) that are not marked as held; a tap opens the list to mark them. Only for a person who may edit
/// the journal while the center's subscription is active.
class JournalUnmarkedButton extends ConsumerWidget {
  const JournalUnmarkedButton({super.key, required this.groupId});

  final int groupId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final canEdit =
        can(ref.watch(currentRoleProvider), AppAction.journalEdit) &&
        !ref.watch(isReadOnlyProvider);
    final period = ref.watch(journalActivePeriodProvider(groupId)).value;
    if (!canEdit || period == null) return const SizedBox.shrink();

    final lessons =
        ref
            .watch(journalLessonsProvider((groupId: groupId, period: period)))
            .value ??
        const [];

    return Padding(
      padding: const EdgeInsetsDirectional.only(end: AppSpacing.screenH),
      child: AppIconButton(
        icon: LucideIcons.calendarCheck,
        tooltip: context.l10n.journalUnmarkedTitle,
        badge: JournalHeldSheet.candidatesOf(lessons).length,
        onPressed: () =>
            JournalHeldSheet.show(context, groupId: groupId, period: period),
      ),
    );
  }
}
