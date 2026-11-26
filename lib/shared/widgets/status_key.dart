import 'package:flutter/material.dart';
import 'package:nizom_crm_mobile/core/enums/attendance_status.dart';
import 'package:nizom_crm_mobile/core/enums/attendance_status_label.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/shared/widgets/edge_pressable.dart';

/// One attendance key of the journal (DESIGN.md, "StatusKey"): 44 x 44, radius 11, 2 px edge.
/// Selected: the status face (green, amber, red, slate) with its icon; not selected: a grey key
/// with a muted icon. Icon and label are always there, so color is never the only sign.
///
/// [labeled] draws the big variant of the student sheet (icon above the word, full width of its
/// cell). A tap ticks and reports; which status is set is the caller's business.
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
    AttendanceStatus.present => Icons.check_rounded,
    AttendanceStatus.late => Icons.schedule_rounded,
    AttendanceStatus.absent => Icons.close_rounded,
    AttendanceStatus.excused => Icons.assignment_turned_in_outlined,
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

    return EdgePressable(
      onTap: onTap,
      face: face,
      edge: edge,
      borderRadius: AppRadius.keyBorder,
      edgeHeight: AppSizes.edgeTile,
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

/// The four keys of one student in a row ([compact]) or in the student sheet ([StatusKey.labeled]).
class StatusKeyRow extends StatelessWidget {
  const StatusKeyRow({
    super.key,
    required this.value,
    required this.onChanged,
    this.labeled = false,
  });

  /// `null`: not marked yet.
  final AttendanceStatus? value;

  /// `null`: read-only.
  final ValueChanged<AttendanceStatus>? onChanged;
  final bool labeled;

  /// Order of the keys on the canvas: present, late, absent, excused.
  static const List<AttendanceStatus> order = [
    AttendanceStatus.present,
    AttendanceStatus.late,
    AttendanceStatus.absent,
    AttendanceStatus.excused,
  ];

  @override
  Widget build(BuildContext context) {
    final gap = labeled ? AppSpacing.s2 : AppSpacing.s1h;
    final keys = [
      for (final status in order)
        StatusKey(
          status: status,
          selected: status == value,
          labeled: labeled,
          onTap: onChanged == null ? null : () => onChanged!(status),
        ),
    ];
    return Row(
      mainAxisSize: labeled ? MainAxisSize.max : MainAxisSize.min,
      children: [
        for (var i = 0; i < keys.length; i++) ...[
          if (i > 0) SizedBox(width: gap),
          labeled ? Expanded(child: keys[i]) : keys[i],
        ],
      ],
    );
  }
}
