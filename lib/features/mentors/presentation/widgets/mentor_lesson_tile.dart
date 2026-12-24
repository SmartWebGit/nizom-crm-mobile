import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/theme/app_tones.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/features/profile/domain/mentor_dashboard.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_tile.dart';
import 'package:nizom_crm_mobile/shared/widgets/status_badge.dart';

/// A passed lesson on its teacher's card: the topic (or that there is none), the group with the day,
/// and how many came and did not. Nobody marked yet reads "Attendance not marked".
class MentorLessonTile extends StatelessWidget {
  const MentorLessonTile({super.key, required this.lesson, this.onTap});

  final MentorDashboardLesson lesson;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final present = lesson.presentCount;
    final absent = lesson.absentCount;
    return AppTile(
      title: lesson.topic ?? l10n.mentorNoTopic,
      titleMaxLines: 2,
      subtitle: [
        lesson.groupName,
        formatDate(lesson.lessonDate),
      ].where((part) => part.isNotEmpty).join(' · '),
      onTap: onTap,
      bottom: Wrap(
        spacing: AppSpacing.s1h,
        runSpacing: AppSpacing.s1h,
        children: present + absent == 0
            ? [
                StatusBadge(
                  label: l10n.mentorAttendanceNotMarked,
                  tone: AppTone.warning,
                ),
              ]
            : [
                StatusBadge(
                  label: '${l10n.mentorPresent}: $present',
                  tone: AppTone.success,
                ),
                if (absent > 0)
                  StatusBadge(
                    label: '${l10n.mentorAbsent}: $absent',
                    tone: AppTone.error,
                  ),
              ],
      ),
    );
  }
}
