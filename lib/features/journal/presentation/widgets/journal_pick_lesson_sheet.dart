import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/widgets/journal_lesson_strip.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/widgets/journal_month_bar.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_sheet.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_sheet_frame.dart';

/// The month bar and the strip of its lesson days, in a sheet: the way to any lesson that the
/// `‹ ›` steps would take long to reach.
class JournalPickLessonSheet extends StatelessWidget {
  const JournalPickLessonSheet({super.key, required this.groupId});

  final int groupId;

  static Future<void> show(BuildContext context, {required int groupId}) {
    return showAppSheet<void>(
      context,
      builder: (_) => JournalPickLessonSheet(groupId: groupId),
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
