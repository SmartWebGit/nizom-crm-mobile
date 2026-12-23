/// The parts of the SMS screen; a notification about the balance opens the last one.
enum SmsTab {
  log,
  campaigns,
  summary,
  balance;

  /// The short figures above the tabs: the summary and the balance have their own in full.
  bool get hasFigures => this == log || this == campaigns;
}
