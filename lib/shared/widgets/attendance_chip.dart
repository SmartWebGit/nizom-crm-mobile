import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/enums/attendance_status.dart';
import 'package:nizom_crm_mobile/core/enums/attendance_status_label.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/sound/app_sound.dart';
import 'package:nizom_crm_mobile/core/sound/app_sounds.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_pressable_scale.dart';
import 'package:nizom_crm_mobile/shared/widgets/dashed_border.dart';
import 'package:nizom_crm_mobile/shared/widgets/status_badge.dart';

/// An attendance status: a 40-high pill with its color, icon and text (so it does not rely on color
/// alone). Read-only when [onTap] is `null`; otherwise a tap sounds like the status it shows.
///
/// `status == null` is "not marked": a dashed pill with "Mark".
class AttendanceChip extends StatelessWidget {
  const AttendanceChip({
    super.key,
    required this.status,
    required this.onTap,
    this.width = 112,
  });

  final AttendanceStatus? status;

  /// `null` makes the chip read-only (a past lesson that can no longer be edited).
  final VoidCallback? onTap;
  final double width;

  static const double height = 40;

  IconData get _icon => switch (status) {
    null => LucideIcons.plus,
    AttendanceStatus.present => LucideIcons.check,
    AttendanceStatus.absent => LucideIcons.x,
    AttendanceStatus.late => LucideIcons.clock,
    AttendanceStatus.excused => LucideIcons.clipboardCheck,
  };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.appColors;
    final current = status;

    final (Color foreground, Color background) = current == null
        ? (theme.colorScheme.onSurfaceVariant, Colors.transparent)
        : switch (current.tone) {
            StatusTone.success => (
              colors.successText,
              colors.tinted(colors.success),
            ),
            StatusTone.warning => (
              colors.warningText,
              colors.tinted(colors.warning),
            ),
            StatusTone.error => (
              colors.errorText,
              colors.tinted(theme.colorScheme.error),
            ),
            StatusTone.info || StatusTone.neutral => (
              colors.neutralText,
              colors.tinted(colors.neutral),
            ),
          };

    final text = current == null
        ? context.l10n.attendanceUnmarked
        : current.label(context.l10n);

    final pill = SizedBox(
      width: width,
      height: height,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(_icon, size: 16, color: foreground),
            const SizedBox(width: AppSpacing.s1 + 2),
            Flexible(
              child: Text(
                text,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: foreground,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    );

    final tap = onTap;
    final mark = tap == null
        ? null
        : () {
            tap();
            AppSounds.play(current?.sound ?? AppSound.tap);
          };
    final surface = Material(
      color: background,
      shape: const StadiumBorder(),
      clipBehavior: Clip.antiAlias,
      child: current == null
          ? DashedBorder(
              color: colors.inputBorder,
              radius: height / 2,
              child: pill,
            )
          : pill,
    );
    return Semantics(
      button: mark != null,
      label: text,
      excludeSemantics: true,
      onTap: mark,
      child: mark == null
          ? surface
          : AppPressableScale(onTap: mark, child: surface),
    );
  }
}
