/// The three views of the complaints list; `status` of `GET /api/ReceiptComplaints` is `New` or
/// `Resolved`, without it the server gives all.
enum ComplaintFilter {
  open('New'),
  resolved('Resolved'),
  all(null);

  const ComplaintFilter(this.query);

  /// What goes into the `status` query parameter; `null` is not sent.
  final String? query;

  /// The same status as a number (`New` 0, `Resolved` 1), as the body of the Excel export asks for
  /// it (`nizom-docs/api/export.md`); `null` is not sent.
  int? get number => switch (this) {
    ComplaintFilter.open => 0,
    ComplaintFilter.resolved => 1,
    ComplaintFilter.all => null,
  };
}
