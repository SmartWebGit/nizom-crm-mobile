import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/enums/attendance_status.dart';
import 'package:nizom_crm_mobile/core/enums/attendance_status_label.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/shared/widgets/status_badge.dart';
import 'package:nizom_crm_mobile/shared/widgets/status_key.dart';

/// The attendance of a row for someone who only reads the journal (a student): one soft badge with
/// the key's icon and the word ("✓ Был"), "Not marked" without a status. The four keys have an
/// edge, and an edge means "press me"; this badge has none.
class JournalStatusBadge extends StatelessWidget {
  const JournalStatusBadge({super.key, required this.status});

  final AttendanceStatus? status;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final value = status;
    if (value == null) return StatusBadge(label: l10n.journalNotMarked);
    return StatusBadge(
      label: value.label(l10n),
      icon: StatusKey.iconOf(value),
      tone: value.tone,
    );
  }
}
