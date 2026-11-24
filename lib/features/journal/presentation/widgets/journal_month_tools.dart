import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nizom_crm_mobile/core/auth/auth_controller.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/permissions/app_action.dart';
import 'package:nizom_crm_mobile/core/permissions/permissions.dart';
import 'package:nizom_crm_mobile/core/subscription/subscription_provider.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/providers/journal_months_provider.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';

import 'journal_add_lesson_sheet.dart';
import 'journal_held_sheet.dart';

/// Actions over the whole month, above the lesson strip of the day view: an extra lesson, and
/// marking several past lessons as held. Shown only to a person who may edit the journal, and not
/// while the center's subscription is paused.
class JournalMonthTools extends ConsumerWidget {
  const JournalMonthTools({super.key, required this.groupId});

  final int groupId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final canEdit =
        can(ref.watch(currentRoleProvider), AppAction.journalEdit) &&
        !ref.watch(isReadOnlyProvider);
    if (!canEdit) return const SizedBox.shrink();

    final month = ref.watch(journalActiveMonthProvider(groupId)).valueOrNull;

    return Wrap(
      spacing: AppSpacing.s2,
      runSpacing: AppSpacing.s2,
      children: [
        AppButton(
          label: l10n.journalAddLessonButton,
          icon: Icons.add,
          variant: AppButtonVariant.tonal,
          size: AppButtonSize.small,
          expanded: false,
          onPressed: () => JournalAddLessonSheet.show(context, groupId: groupId),
        ),
        if (month != null)
          AppButton(
            label: l10n.journalMarkHeldButton,
            icon: Icons.done_all,
            variant: AppButtonVariant.tonal,
            size: AppButtonSize.small,
            expanded: false,
            onPressed: () => JournalHeldSheet.show(
              context,
              groupId: groupId,
              month: month,
            ),
          ),
      ],
    );
  }
}
