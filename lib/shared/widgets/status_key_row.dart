import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/enums/attendance_status.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/shared/widgets/status_key.dart';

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
