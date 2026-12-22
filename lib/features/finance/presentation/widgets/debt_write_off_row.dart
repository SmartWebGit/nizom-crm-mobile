import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/core/utils/format.dart';
import 'package:nizom_crm_mobile/features/finance/domain/debt_write_off.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_icon_square.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_tile.dart';

/// One forgiven month: the student, the group and month, why, by whom and when, and the sum. On
/// the student's own card ([showStudent] off) the group and month come first.
class DebtWriteOffRow extends StatelessWidget {
  const DebtWriteOffRow({
    super.key,
    required this.writeOff,
    this.showStudent = true,
    this.onTap,
  });

  final DebtWriteOff writeOff;
  final bool showStudent;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tone = context.appColors.soft(AppTone.neutral);
    final month = writeOff.month;
    final year = writeOff.year;
    final who = writeOff.performedByName;
    final exact = writeOff.exactAmount;
    final period = [
      ?writeOff.groupName,
      if (month != null && year != null) formatMonthYear(l10n, month, year),
    ].join(' · ');
    final title = showStudent || period.isEmpty ? writeOff.studentName : period;
    return AppTile(
      title: title,
      titleMaxLines: 2,
      subtitle: [
        if (title != period) period,
        writeOff.reason,
        [
          formatDate(writeOff.writtenOffAt),
          if (who != null) l10n.writeOffBy(who),
        ].join(' · '),
        if (exact != null && exact != writeOff.amount)
          l10n.writeOffExactAmount(formatTjs(exact)),
      ].where((line) => line.isNotEmpty).join('\n'),
      subtitleMaxLines: 5,
      leading: AppIconSquare(
        icon: LucideIcons.badgeMinus,
        background: tone.background,
        foreground: tone.foreground,
      ),
      trailing: Text(
        formatTjs(writeOff.amount),
        maxLines: 1,
        style: Theme.of(context).textTheme.titleSmall
            ?.copyWith(fontWeight: FontWeight.w800),
      ),
      onTap: onTap,
    );
  }
}
