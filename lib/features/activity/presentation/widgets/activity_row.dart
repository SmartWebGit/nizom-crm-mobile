import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/navigation/app_modules.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/features/activity/domain/activity_item.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_tile.dart';

/// One line of the feed: the server's title, its description and who did it and when. A tap opens
/// the card of the main object (a student, a group, a cluster group) when there is one.
class ActivityRow extends StatelessWidget {
  const ActivityRow({super.key, required this.item, this.skeleton = false});

  final ActivityItem item;

  /// The made-up row of the first-load skeleton: opens nothing.
  final bool skeleton;

  /// The card a [type] and [id] of an event lead to, or `null` for an object with no screen.
  static String? cardPath(String? type, int? id) {
    if (id == null || id <= 0) return null;
    return switch (type) {
      'Student' => AppRoutes.studentCard(id),
      'Group' => '${AppRoutes.groups}/$id',
      'ClusterGroup' => AppRoutes.cohort(id),
      _ => null,
    };
  }

  @override
  Widget build(BuildContext context) {
    final path = skeleton ? null : cardPath(item.subjectType, item.subjectId);
    final caption = [
      if (item.byUser) ?item.actorName else context.l10n.activitySystem,
      formatDateTime(item.createdAt),
    ].join(' · ');
    return AppTile(
      title: item.title,
      titleMaxLines: 2,
      subtitle: [?item.description, caption].join('\n'),
      subtitleMaxLines: 5,
      onTap: path == null ? null : () => context.push(path),
    );
  }
}
