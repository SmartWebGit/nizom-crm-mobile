/// What the "payment start date" form needs to know about the course group or the cluster group.
class BillingStartSubject {
  const BillingStartSubject({
    required this.startDate,
    required this.billingStartDate,
    required this.started,
    required this.durationMonth,
  });

  final DateTime? startDate;

  /// `null`: payments count from the launch.
  final DateTime? billingStartDate;
  final bool started;
  final int? durationMonth;

  /// How far before the start payments may begin (`group-activation.md` §8).
  static const maxDaysBefore = 31;

  /// The earliest day the payments may count from.
  DateTime? get earliest => switch (startDate) {
    final start? => DateTime(
      start.year,
      start.month,
      start.day - maxDaysBefore,
    ),
    null => null,
  };
}
