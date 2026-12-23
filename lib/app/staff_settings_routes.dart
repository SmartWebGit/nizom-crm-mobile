import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:nizom_crm_mobile/core/navigation/app_modules.dart';
import 'package:nizom_crm_mobile/features/audit/presentation/screens/audit_screen.dart';
import 'package:nizom_crm_mobile/features/audit/presentation/screens/export_logs_screen.dart';
import 'package:nizom_crm_mobile/features/audit/presentation/screens/login_log_screen.dart';
import 'package:nizom_crm_mobile/features/settings/presentation/screens/notification_settings_screen.dart';
import 'package:nizom_crm_mobile/features/settings/presentation/screens/printers_screen.dart';
import 'package:nizom_crm_mobile/features/sms/domain/sms_campaign_draft.dart';
import 'package:nizom_crm_mobile/features/sms/presentation/screens/sms_campaign_new_screen.dart';
import 'package:nizom_crm_mobile/features/sms/presentation/screens/sms_screen.dart';
import 'package:nizom_crm_mobile/features/sms/presentation/screens/sms_templates_screen.dart';
import 'package:nizom_crm_mobile/features/sms/presentation/sms_tab.dart';

/// The branch's SMS, settings and journals ("More" → "Settings"). Same rules as
/// [staffScreenRoutes]: each covers the whole app and comes back with "‹".
List<RouteBase> staffSettingsRoutes(GlobalKey<NavigatorState> root) => [
  GoRoute(
    path: AppRoutes.smsTemplates,
    parentNavigatorKey: root,
    builder: (_, _) => const SmsTemplatesScreen(),
  ),
  GoRoute(
    path: AppRoutes.sms,
    parentNavigatorKey: root,
    // A link opens one tab; the key makes the open screen follow another link (and not `sms/new`
    // opened over it).
    builder: (_, state) => SmsScreen(
      key: ValueKey(state.uri.queryParameters['tab']),
      initialTab: SmsTab.values.asNameMap()[state.uri.queryParameters['tab']],
    ),
    routes: [
      GoRoute(
        path: 'new',
        parentNavigatorKey: root,
        builder: (_, state) => switch (state.extra) {
          final SmsCampaignDraft draft => SmsCampaignNewScreen(initial: draft),
          final SmsCampaignPrefill prefill => SmsCampaignNewScreen(
            initial: prefill.draft,
            initialNames: prefill.names,
          ),
          _ => const SmsCampaignNewScreen(),
        },
      ),
    ],
  ),
  GoRoute(
    path: AppRoutes.notificationSettings,
    parentNavigatorKey: root,
    builder: (_, _) => const NotificationSettingsScreen(),
  ),
  GoRoute(
    path: AppRoutes.printers,
    parentNavigatorKey: root,
    builder: (_, _) => const PrintersScreen(),
  ),
  GoRoute(
    path: AppRoutes.audit,
    parentNavigatorKey: root,
    builder: (_, _) => const AuditScreen(),
  ),
  GoRoute(
    path: AppRoutes.exportLogs,
    parentNavigatorKey: root,
    builder: (_, _) => const ExportLogsScreen(),
  ),
  GoRoute(
    path: AppRoutes.loginLog,
    parentNavigatorKey: root,
    builder: (_, _) => const LoginLogScreen(),
  ),
];
