import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_tones.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/features/clusters/domain/subgroup_lesson.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_tile.dart';
import 'package:nizom_crm_mobile/shared/widgets/status_badge.dart';

/// One past lesson of a subgroup: who taught it, the day, and whether it was held.
class SubgroupLessonRow extends StatelessWidget {
  const SubgroupLessonRow({super.key, required this.lesson});

  final SubgroupLesson lesson;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final mentor = lesson.mentorName;
    return AppTile(
      title: mentor ?? l10n.clustersWhoTaughtNobody,
      titleMaxLines: 2,
      subtitle: [
        formatDate(lesson.date),
        if (mentor != null && !lesson.mentorInTeam)
          l10n.clustersMentorNotInTeam,
      ].join(' · '),
      trailing: StatusBadge(
        label: lesson.held ? l10n.journalLessonHeld : l10n.journalNotMarked,
        tone: lesson.held ? AppTone.success : AppTone.warning,
      ),
    );
  }
}
