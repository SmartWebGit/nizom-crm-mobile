/// Section of a notification (`nizom-docs/api/notifications.md`, "Категории и виды"). Each one is
/// also an Android channel for push (`nizom-docs/api/push.md`, "Каналы Android"): the channel ids
/// are fixed by the backend and must never change.
enum NotificationCategory {
  tasks('Tasks', 'tasks'),
  academic('Academic', 'academic'),
  payments('Payments', 'payments'),
  cashControl('CashControl', 'cash_control'),
  payroll('Payroll', 'payroll'),
  crm('Crm', 'crm'),
  system('System', 'system');

  const NotificationCategory(this.key, this.channelId);

  /// The name the API sends in `category`.
  final String key;

  /// The Android notification channel the backend puts this section's push in.
  final String channelId;

  /// Unknown or missing: `system`, the channel the backend also falls back to.
  static NotificationCategory parse(Object? value) {
    for (final category in values) {
      if (category.key == value) return category;
    }
    return system;
  }
}
