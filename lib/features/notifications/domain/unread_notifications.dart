/// `GET /api/notifications/unread-count`: [total] not read yet (the "Непрочитанные" tab), [unseen]
/// not shown yet (the badge on the bell; opening the list clears it, the rows stay unread).
class UnreadNotifications {
  const UnreadNotifications({required this.total, required this.unseen});

  static const none = UnreadNotifications(total: 0, unseen: 0);

  final int total;
  final int unseen;
}
