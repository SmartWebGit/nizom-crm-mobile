import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/features/audit/domain/audit_logs.dart';
import 'package:nizom_crm_mobile/features/audit/presentation/audit_labels.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_tile.dart';
import 'package:nizom_crm_mobile/shared/widgets/status_badge.dart';

/// A sign-in attempt of one known person: when, the device with the address, and how it ended (the
/// log of everybody has [LoginLogRow], which starts with the name).
class LoginAttemptTile extends StatelessWidget {
  const LoginAttemptTile({super.key, required this.log});

  final LoginLog log;

  @override
  Widget build(BuildContext context) {
    final result = log.result;
    final from = [?shortUserAgent(log.userAgent), ?log.ipAddress].join(' · ');
    return AppTile(
      title: formatDateTime(log.occurredAt),
      subtitle: from.isEmpty ? null : from,
      bottom: result == null
          ? null
          : Align(
              alignment: AlignmentDirectional.centerStart,
              child: StatusBadge(
                label: result.label(context.l10n),
                tone: result.tone,
              ),
            ),
    );
  }
}
