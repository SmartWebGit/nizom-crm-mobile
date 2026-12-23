import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/features/clusters/domain/lesson_dates_result.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_sheet.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_sheet_frame.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_tile.dart';
import 'package:nizom_crm_mobile/shared/widgets/user_avatar.dart';

/// "Who teaches" after the lesson dates were saved: each mentor with their days, then what the
/// server decided itself (the web's `LessonDatesResultModal`).
class LessonDatesResultSheet extends StatelessWidget {
  const LessonDatesResultSheet({super.key, required this.result});

  final LessonDatesResult result;

  static Future<void> show(BuildContext context, LessonDatesResult result) =>
      showAppSheet<void>(
        context,
        builder: (_) => LessonDatesResultSheet(result: result),
      );

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final notes = [
      if (result.autoCount > 0) l10n.clustersDatesShared(result.autoCount),
      if (result.keptCount > 0) l10n.clustersDatesKept(result.keptCount),
      if (result.overlapCount > 0)
        l10n.clustersDatesOverlap(result.overlapCount),
    ];

    return AppSheetFrame(
      title: l10n.clustersDatesMentorsTitle,
      footer: AppButton(
        label: l10n.done,
        onPressed: () => Navigator.of(context).pop(),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final mentor in result.byMentor) ...[
            AppTile(
              title: mentor.name,
              titleMaxLines: 2,
              subtitle: [
                l10n.clustersSubgroupDatesCount(mentor.dates.length),
                mentor.dates
                    .map((day) => formatDayMonthShort(l10n, day))
                    .join(', '),
              ].join('\n'),
              subtitleMaxLines: 12,
              leading: UserAvatar(name: mentor.name, id: mentor.mentorId),
            ),
            const SizedBox(height: AppSpacing.s1h),
          ],
          for (final note in notes) ...[
            const SizedBox(height: AppSpacing.s1),
            Text(
              note,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
