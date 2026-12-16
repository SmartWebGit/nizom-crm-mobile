import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/enums/role_label.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/features/audit/domain/audit_logs.dart';
import 'package:nizom_crm_mobile/features/audit/presentation/audit_labels.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_icon_square.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_tile.dart';

/// One export: what, who (and their role), when, the branch, rows and columns.
class ExportLogRow extends StatelessWidget {
  const ExportLogRow({super.key, required this.log, this.showBranch = false});

  final ExportLog log;
  final bool showBranch;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tone = context.appColors.soft(AppTone.info);
    final role = log.userRole;
    return AppTile(
      title: auditExportLabel(l10n, log.exportType),
      subtitle: [
        [
          log.userName ?? l10n.auditExportDeletedUser,
          if (role != null) role.label(l10n),
        ].join(' · '),
        [
          formatDateTime(log.createdAt),
          if (showBranch) log.centerName ?? l10n.auditExportAllBranches,
        ].join(' · '),
        [
          l10n.auditExportRows(log.rowCount),
          if (log.columnCount > 0) l10n.auditExportColumns(log.columnCount),
        ].join(' · '),
      ].join('\n'),
      subtitleMaxLines: 3,
      leading: AppIconSquare(
        icon: LucideIcons.fileDown,
        background: tone.background,
        foreground: tone.foreground,
      ),
    );
  }
}
