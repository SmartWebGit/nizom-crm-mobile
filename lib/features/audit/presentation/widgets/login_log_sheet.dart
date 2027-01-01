import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/features/audit/domain/audit_logs.dart';
import 'package:nizom_crm_mobile/features/audit/presentation/audit_labels.dart';
import 'package:nizom_crm_mobile/features/audit/presentation/providers/audit_providers.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_sheet.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_sheet_frame.dart';
import 'package:nizom_crm_mobile/shared/widgets/info_item.dart';
import 'package:nizom_crm_mobile/shared/widgets/status_badge.dart';

/// One sign-in attempt in full, with two ways to narrow the log: to this employee's attempts or to
/// everything from this IP address ("what else came from there").
class LoginLogSheet extends ConsumerWidget {
  const LoginLogSheet({super.key, required this.log});

  final LoginLog log;

  static Future<void> show(BuildContext context, LoginLog log) =>
      showAppSheet<void>(context, builder: (_) => LoginLogSheet(log: log));

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final result = log.result;
    final userId = log.userId;
    final userName = log.userName;
    final ip = log.ipAddress;
    final device = shortUserAgent(log.userAgent);
    final hasUserFilter = userId != null && userName != null;
    final hasIpFilter = ip != null;
    const gap = SizedBox(height: AppSpacing.s2);
    return AppSheetFrame(
      title: l10n.auditLoginsTitle,
      footer: !hasUserFilter && !hasIpFilter
          ? null
          : Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: AppSpacing.s2,
              children: [
                if (hasUserFilter)
                  AppButton(
                    label: l10n.auditOnlyThisUser,
                    variant: AppButtonVariant.outline,
                    onPressed: () {
                      ref
                          .read(auditLoginUserProvider.notifier)
                          .set(userId, userName);
                      Navigator.of(context).pop();
                    },
                  ),
                if (hasIpFilter)
                  AppButton(
                    label: l10n.auditOnlyThisIp,
                    variant: AppButtonVariant.outline,
                    onPressed: () {
                      ref.read(auditLoginIpProvider.notifier).set(ip, ip);
                      Navigator.of(context).pop();
                    },
                  ),
              ],
            ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          InfoItem(
            label: l10n.auditWho,
            value: userName ?? l10n.auditLoginsUnknown,
          ),
          if (log.login != null) ...[
            gap,
            InfoItem(label: l10n.auditLoginsLoginLabel, value: log.login),
          ],
          gap,
          InfoItem(
            label: l10n.auditWhen,
            value: formatDateTime(log.occurredAt),
          ),
          if (log.centerName != null) ...[
            gap,
            InfoItem(label: l10n.auditBranch, value: log.centerName),
          ],
          if (ip != null) ...[gap, InfoItem(label: l10n.auditIp, value: ip)],
          if (device != null) ...[
            gap,
            InfoItem(label: l10n.auditLoginsDevice, value: device),
          ],
          if (result != null) ...[
            const SizedBox(height: AppSpacing.s3),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: StatusBadge(label: result.label(l10n), tone: result.tone),
            ),
          ],
        ],
      ),
    );
  }
}
