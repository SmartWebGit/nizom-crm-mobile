import 'package:nizom_crm_mobile/features/notifications/data/push_messaging.dart';
import 'package:nizom_crm_mobile/features/notifications/domain/notification_category.dart';
import 'package:nizom_crm_mobile/l10n/app_localizations.dart';

/// Every Android channel the backend sends to, named in the app's language. Payroll and CRM are
/// quiet ("default" importance), the rest pop up (`nizom-docs/api/push.md`, "Каналы Android").
List<PushChannel> pushChannels(AppLocalizations l10n) => [
  for (final category in NotificationCategory.values) _channel(l10n, category),
];

/// The channel of a push by its id; an unknown id goes to `system`, as on the backend.
PushChannel pushChannelFor(AppLocalizations l10n, String channelId) {
  final category = NotificationCategory.values.firstWhere(
    (c) => c.channelId == channelId,
    orElse: () => NotificationCategory.system,
  );
  return _channel(l10n, category);
}

PushChannel _channel(AppLocalizations l10n, NotificationCategory category) => (
  id: category.channelId,
  name: _name(l10n, category),
  important:
      category != NotificationCategory.payroll &&
      category != NotificationCategory.crm,
);

String _name(AppLocalizations l10n, NotificationCategory category) =>
    switch (category) {
      NotificationCategory.tasks => l10n.pushChannelTasks,
      NotificationCategory.academic => l10n.pushChannelAcademic,
      NotificationCategory.payments => l10n.pushChannelPayments,
      NotificationCategory.cashControl => l10n.pushChannelCashControl,
      NotificationCategory.payroll => l10n.pushChannelPayroll,
      NotificationCategory.crm => l10n.pushChannelCrm,
      NotificationCategory.system => l10n.pushChannelSystem,
    };
