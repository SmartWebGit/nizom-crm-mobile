/// The three views of the complaints list; `status` of `GET /api/ReceiptComplaints` is `New` or
/// `Resolved`, without it the server gives all.
enum ComplaintFilter {
  open('New'),
  resolved('Resolved'),
  all(null);

  const ComplaintFilter(this.query);

  /// What goes into the `status` query parameter; `null` is not sent.
  final String? query;
}
