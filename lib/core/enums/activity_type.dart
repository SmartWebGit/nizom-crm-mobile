/// The kinds of feed events the "Activity" filter offers (`type` of `GET /api/Activities/recent`,
/// `nizom-docs/api/activities.md`). The server filters by one exact value, so each kind is one
/// `type`; the feed itself has more kinds, they show under "All".
enum ActivityType {
  walletTopUp('wallet_topup'),
  chargeFailed('group_charge_failed_insufficient'),
  transactionReversed('transaction_reversed'),
  discountAssigned('discount_assigned'),
  studentAdded('student_added_to_group'),
  studentRemoved('student_removed_from_group'),
  studentTransferred('student_transferred_group'),
  groupCreated('group_created'),
  lessonCancelled('lesson_cancelled');

  const ActivityType(this.value);

  /// What goes into the `type` query parameter.
  final String value;
}
