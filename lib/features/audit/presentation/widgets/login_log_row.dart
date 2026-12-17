import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/features/audit/domain/audit_logs.dart';
import 'package:nizom_crm_mobile/features/audit/presentation/audit_labels.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_tile.dart';
import 'package:nizom_crm_mobile/shared/widgets/status_badge.dart';

/// One sign-in attempt: who (or the login typed), when, from where and the device, the result.
class LoginLogRow extends StatelessWidget {
  const LoginLogRow({
    super.key,
    required this.log,
    this.showBranch = false,
    this.onTap,
  });

  final LoginLog log;
  final bool showBranch;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final result = log.result;
    final login = log.login;
    final device = shortUserAgent(log.userAgent);
    final branch = log.centerName;
    return AppTile(
      title: log.userName ?? l10n.auditLoginsUnknown,
      subtitle: [
        if (login != null) l10n.auditLoginsLogin(login),
        [
          formatDateTime(log.occurredAt),
          if (showBranch && branch != null) branch,
        ].join(' · '),
        [?log.ipAddress, ?device].join(' · '),
      ].where((line) => line.isNotEmpty).join('\n'),
      subtitleMaxLines: 3,
      bottom: result == null
          ? null
          : Align(
              alignment: AlignmentDirectional.centerStart,
              child: StatusBadge(label: result.label(l10n), tone: result.tone),
            ),
      onTap: onTap,
    );
  }
}
