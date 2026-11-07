import 'package:flutter/material.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/groups/domain/group.dart';
import 'package:nizom_crm_mobile/shared/widgets/info_panel.dart';

import 'weekday_chips.dart';

class GroupSchedulePanel extends StatelessWidget {
  const GroupSchedulePanel({super.key, required this.group});

  final Group group;

  @override
  Widget build(BuildContext context) {
    return InfoPanel(
      title: context.l10n.groupSchedule,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(group.timeRange, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: AppSpacing.s2),
          WeekdayChips(activeDays: group.lessonDays),
        ],
      ),
    );
  }
}
