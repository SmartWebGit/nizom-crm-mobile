import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/core/utils/format.dart';
import 'package:nizom_crm_mobile/features/finance/domain/cash_control_issues.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/finance_labels.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_icon_square.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_tile.dart';
import 'package:nizom_crm_mobile/shared/widgets/phone_call_button.dart';

/// One suspicious number: why it is suspicious, whose it is (an employee's, the students' and
/// whether it is a parent's) and, for a changed one, what it was and who changed it. The phone
/// button rings it: whose it is, is easiest asked.
class CashSuspiciousPhoneRow extends StatelessWidget {
  const CashSuspiciousPhoneRow({super.key, required this.phone, this.onTap});

  final SuspiciousPhone phone;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final reason = phone.reason;
    final tone = context.appColors.soft(AppTone.warning);
    final employee = phone.employeeName;
    final oldPhone = phone.oldPhone;
    final changedBy = phone.changedByName;
    return AppTile(
      title: formatPhone(phone.phone),
      subtitle: [
        if (reason != null) reason.label(l10n),
        if (reason != null) reason.hint(l10n),
        if (employee != null) l10n.cashPhoneEmployee(employee),
        for (final student in phone.students)
          [
            ?student.studentName,
            if (student.isGuardianPhone) l10n.cashPhoneGuardian,
          ].join(' · '),
        if (oldPhone != null) l10n.cashPhoneWas(formatPhone(oldPhone)),
        if (changedBy != null)
          l10n.cashPhoneChangedBy(changedBy, formatDateTime(phone.changedAt)),
      ].where((line) => line.isNotEmpty).join('\n'),
      subtitleMaxLines: 8,
      state: TileState.attention,
      leading: AppIconSquare(
        icon: LucideIcons.phoneOff,
        background: tone.background,
        foreground: tone.foreground,
      ),
      trailing: PhoneCallButton(phone: phone.phone),
      onTap: onTap,
    );
  }
}
