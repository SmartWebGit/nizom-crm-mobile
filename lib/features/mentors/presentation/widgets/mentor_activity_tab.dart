import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/features/activity/presentation/widgets/activity_row.dart';
import 'package:nizom_crm_mobile/features/profile/domain/mentor_dashboard.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_tile.dart';
import 'package:nizom_crm_mobile/shared/widgets/empty_state.dart';

/// "Активность" of a teacher's card: the last events of their groups in the server's own words. A
/// tap opens the card of what the event is about (a student, a group) when there is one.
class MentorActivityTab extends StatelessWidget {
  const MentorActivityTab({
    super.key,
    required this.activities,
    required this.onOpen,
  });

  final List<MentorActivityItem> activities;
  final ValueChanged<String> onOpen;

  @override
  Widget build(BuildContext context) {
    if (activities.isEmpty) {
      return EmptyState(
        message: context.l10n.mentorNoActivities,
        icon: LucideIcons.activity,
        framed: false,
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.s1h,
      children: [for (final item in activities) _row(item)],
    );
  }

  Widget _row(MentorActivityItem item) {
    final path = ActivityRow.cardPath(item.subjectType, item.subjectId);
    return AppTile(
      title: item.title,
      titleMaxLines: 2,
      subtitle: [
        item.description ?? '',
        formatDateTime(item.createdAt),
      ].where((line) => line.isNotEmpty).join('\n'),
      subtitleMaxLines: 5,
      onTap: path == null ? null : () => onOpen(path),
    );
  }
}
