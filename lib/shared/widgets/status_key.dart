import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/enums/attendance_status.dart';
import 'package:nizom_crm_mobile/core/enums/attendance_status_label.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/sound/app_sounds.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/shared/widgets/edge_pressable.dart';

/// One attendance key of the journal (DESIGN.md, "StatusKey"): 44 x 44, radius 11, 2 px edge.
/// Selected: the status face (green, amber, red, slate) with its icon; not selected: a grey key
/// with a muted icon. Icon and label are always there, so color is never the only sign.
///
/// [labeled] draws the big variant of the student sheet (icon above the word, full width of its
/// cell). A tap ticks, plays the note of the status and reports; which status is set is the caller's
/// business.
class StatusKey extends StatelessWidget {
  const StatusKey({
    super.key,
    required this.status,
    required this.selected,
    required this.onTap,
    this.labeled = false,
  });

  final AttendanceStatus status;
  final bool selected;

  /// `null`: read-only (a lesson in the future, a closed month).
  final VoidCallback? onTap;
  final bool labeled;

  static IconData iconOf(AttendanceStatus status) => switch (status) {
    AttendanceStatus.present => LucideIcons.check,
    AttendanceStatus.late => LucideIcons.clock,
    AttendanceStatus.absent => LucideIcons.x,
    AttendanceStatus.excused => LucideIcons.clipboardCheck,
  };

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final scheme = Theme.of(context).colorScheme;

    final (Color face, Color edge, Color foreground) = !selected
        ? (colors.secondaryFill, colors.secondaryEdge, scheme.onSurfaceVariant)
        : switch (status) {
            AttendanceStatus.present => (
              colors.successFill,
              colors.successEdge,
              colors.onSuccess,
            ),
            AttendanceStatus.late => (
              colors.warningFill,
              colors.warningEdge,
              colors.onWarning,
            ),
            AttendanceStatus.absent => (
              colors.errorFill,
              colors.errorEdge,
              colors.onSuccess,
            ),
            AttendanceStatus.excused => (
              colors.neutral,
              colors.neutralEdge,
              colors.onSuccess,
            ),
          };

    final label = status.label(context.l10n);
    final icon = Icon(
      iconOf(status),
      color: foreground,
      size: labeled ? 24 : 22,
    );

    final tap = onTap;
    return EdgePressable(
      onTap: tap == null
          ? null
          : () {
              tap();
              AppSounds.play(status.sound);
            },
      face: face,
      edge: edge,
      borderRadius: AppRadius.keyBorder,
      selected: selected,
      semanticLabel: label,
      child: labeled
          ? SizedBox(
              height: AppSizes.rowTall - AppSizes.edgeTile,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  icon,
                  const SizedBox(height: AppSpacing.s1),
                  Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.labelMedium
                        ?.copyWith(color: foreground),
                  ),
                ],
              ),
            )
          : SizedBox.square(dimension: AppSizes.statusKey, child: icon),
    );
  }
}
