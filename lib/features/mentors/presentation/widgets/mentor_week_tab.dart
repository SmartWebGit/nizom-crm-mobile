import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/features/profile/domain/mentor_dashboard.dart';
import 'package:nizom_crm_mobile/features/profile/domain/mentor_week.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/widgets/mentor_week_days.dart';
import 'package:nizom_crm_mobile/shared/widgets/empty_state.dart';

/// "Неделя" of a teacher's card: when and where they teach, today first.
class MentorWeekTab extends StatelessWidget {
  const MentorWeekTab({
    super.key,
    required this.schedule,
    required this.now,
    required this.onOpenGroup,
  });

  final List<MentorScheduleItem> schedule;

  /// Dushanbe wall clock.
  final DateTime now;
  final ValueChanged<int> onOpenGroup;

  @override
  Widget build(BuildContext context) {
    final week = MentorWeek.from(schedule, now);
    if (week.lessonsCount == 0) {
      return EmptyState(
        message: context.l10n.mentorNoSchedule,
        icon: LucideIcons.calendar,
        framed: false,
      );
    }
    return MentorWeekDays(week: week, onOpenGroup: onOpenGroup);
  }
}
