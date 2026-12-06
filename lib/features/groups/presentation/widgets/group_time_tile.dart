import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';

/// 52 x 52 tile at the start of a group card: the day (or "now") over the start time; blue with
/// white text while the lesson goes on, grey with a flag for a finished course.
class GroupTimeTile extends StatelessWidget {
  const GroupTimeTile({
    super.key,
    required this.caption,
    required this.time,
    required this.live,
    required this.done,
  });

  final String? caption;

  /// `null`: a finished course, a flag stands instead.
  final String? time;
  final bool live;
  final bool done;

  static const double _size = 52;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final theme = Theme.of(context);
    final caption = this.caption;
    final time = this.time;
    final foreground = live
        ? colors.onSuccess
        : done
        ? theme.colorScheme.onSurfaceVariant
        : colors.primaryText;
    return Container(
      // At least a square; a bigger system text makes it grow instead of cutting the words.
      constraints: const BoxConstraints(minWidth: _size, minHeight: _size),
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s1),
      decoration: BoxDecoration(
        color: live
            ? colors.primaryFill
            : done
            ? colors.secondaryFill
            : colors.primarySoft,
        borderRadius: AppRadius.avatarBorder,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (caption != null)
            Text(
              caption,
              maxLines: 1,
              style: theme.textTheme.labelSmall?.copyWith(
                color: foreground,
                letterSpacing: 0,
              ),
            ),
          if (time == null)
            Icon(LucideIcons.flag, size: 18, color: foreground)
          else
            Text(
              time,
              style: theme.textTheme.titleSmall?.copyWith(
                color: foreground,
                fontWeight: FontWeight.w800,
              ),
            ),
        ],
      ),
    );
  }
}
