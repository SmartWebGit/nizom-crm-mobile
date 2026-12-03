import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/journal/domain/journal_view.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/providers/journal_navigation_provider.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/providers/journal_row_mode_provider.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_segmented.dart';

/// The row over the month table (DESIGN.md, "Журнал · месяц"): "Attendance / Grades" and the "Day"
/// button that goes back to the day view.
class JournalMonthControls extends ConsumerWidget {
  const JournalMonthControls({super.key, required this.groupId});

  final int groupId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;

    return Row(
      children: [
        Expanded(
          child: AppSegmented<JournalRowMode>(
            selected: ref.watch(journalMonthLayerProvider(groupId)),
            onChanged: (layer) =>
                ref.read(journalMonthLayerProvider(groupId).notifier).state =
                    layer,
            segments: [
              AppSegment(
                value: JournalRowMode.attendance,
                label: l10n.journalEntryAttendance,
              ),
              AppSegment(
                value: JournalRowMode.grades,
                label: l10n.journalGrades,
              ),
            ],
          ),
        ),
        const SizedBox(width: AppSpacing.s2),
        AppButton(
          label: l10n.journalViewDay,
          icon: LucideIcons.calendarDays,
          variant: AppButtonVariant.outline,
          size: AppButtonSize.small,
          expanded: false,
          onPressed: () => ref
              .read(journalNavProvider(groupId).notifier)
              .selectView(JournalView.day),
        ),
      ],
    );
  }
}
