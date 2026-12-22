/// How students added before the activation pay their first period when payments count from a
/// day before it (`group-activation.md` §8.1): the whole period, or only the lessons left.
enum FirstPeriod {
  full('Full'),
  lessons('Lessons');

  const FirstPeriod(this.apiValue);

  /// The `firstPeriod` query value.
  final String apiValue;
}

/// `code` of "the group started today with an earlier payment start: say how the first period is
/// paid" (nothing saved).
const firstPeriodRequiredCode = 'JOIN_FIRST_PERIOD_REQUIRED';
