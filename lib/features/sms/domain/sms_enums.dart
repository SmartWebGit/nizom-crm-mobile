/// The enums of the SMS API (`nizom-docs/api/sms-monitoring.md`, "Значения enum'ов"). In JSON they
/// are numbers in the order below; [values] index is the backend's number.
library;

/// Reads an enum sent as its number; `null` when it is missing or unknown.
T? _byIndex<T>(List<T> values, Object? value) {
  if (value is! num) return null;
  final index = value.toInt();
  return index >= 0 && index < values.length ? values[index] : null;
}

/// What happened to one SMS (`status`).
enum SmsLogStatus {
  sent,
  failed,
  blocked,
  queued,
  skipped;

  static SmsLogStatus? parse(Object? value) => _byIndex(values, value);
}

/// Whether a sent SMS reached the phone (`deliveryStatus`, only for a sent one).
enum SmsDeliveryStatus {
  pending,
  delivered,
  undelivered,
  expired,
  unknown;

  static SmsDeliveryStatus? parse(Object? value) => _byIndex(values, value);
}

/// Why an SMS was not sent on purpose (`skipReason`, only for a skipped one).
enum SmsSkipReason {
  noPhone,
  eventDisabled,
  legacyFlagOff,
  invalidPhone,
  cancelled,
  demoCenter;

  static SmsSkipReason? parse(Object? value) => _byIndex(values, value);
}

/// Who started the SMS (`source`).
enum SmsSource {
  auto,
  manual,
  bulk,
  test;

  static SmsSource? parse(Object? value) => _byIndex(values, value);
}

/// Who got the SMS (`recipientType`).
enum SmsRecipientType {
  phoneNumber,
  student,
  mentor,
  employee,
  centerContact,
  user,
  guardian;

  static SmsRecipientType? parse(Object? value) => _byIndex(values, value);
}

/// What an SMS is about (`relatedEntityType`, only in the details).
enum SmsRelatedEntityType {
  group,
  clusterGroup,
  task,
  transaction,
  accountLog,
  payrollRecord;

  static SmsRelatedEntityType? parse(Object? value) => _byIndex(values, value);
}

/// Why the branch's SMS balance moved (`SmsBalanceLedgerType`).
enum SmsLedgerType {
  grant,
  send,
  refund,
  adminAdjust;

  static SmsLedgerType? parse(Object? value) => _byIndex(values, value);
}

/// Where a campaign is (`SmsCampaignStatus`).
enum SmsCampaignStatus {
  queued,
  sending,
  completed,
  cancelled,
  scheduled;

  static SmsCampaignStatus? parse(Object? value) => _byIndex(values, value);

  /// Still going or waiting: the campaign may be cancelled.
  bool get canCancel => this == queued || this == sending || this == scheduled;
}

/// Whom a campaign goes to (`SmsAudienceType`, `api/sms-campaigns.md`, "Аудитория").
enum SmsAudienceType {
  allStudents,
  groups,
  clusterGroups,
  students,
  debtors,
  employees,
  mentors,
  phoneNumbers;

  static SmsAudienceType? parse(Object? value) => _byIndex(values, value);

  /// A student audience: the SMS may go to the students, their parents or both.
  bool get hasStudents =>
      this != employees && this != mentors && this != phoneNumbers;

  /// The audience is a picked list of groups, cohorts or students.
  bool get takesIds =>
      this == groups || this == clusterGroups || this == students;
}

/// For a student audience: the students, their parents, or both (`SmsAudienceRecipients`).
enum SmsAudienceRecipients {
  students,
  guardians,
  studentsAndGuardians;

  static SmsAudienceRecipients? parse(Object? value) => _byIndex(values, value);
}

/// An event an automatic SMS goes out on (`SmsEventType`). The log sends its number (the order
/// below), the templates its name ([key]).
enum SmsEventType {
  mentorWelcome('MentorWelcome'),
  studentWelcome('StudentWelcome'),
  employeeWelcome('EmployeeWelcome'),
  otp('Otp'),
  taskCriticalReminder('TaskCriticalReminder'),
  walletTopUp('WalletTopUp'),
  walletCharge('WalletCharge'),
  walletInsufficientFunds('WalletInsufficientFunds'),
  walletCodeBackfill('WalletCodeBackfill'),
  tariffAssigned('TariffAssigned'),
  subscriptionGraceStarted('SubscriptionGraceStarted'),
  subscriptionReadOnly('SubscriptionReadOnly'),
  smsBalanceLow('SmsBalanceLow'),
  smsBalanceExhausted('SmsBalanceExhausted'),
  subscriptionResumed('SubscriptionResumed'),
  custom('Custom'),
  walletWithdraw('WalletWithdraw'),
  walletReversal('WalletReversal'),
  payrollPaid('PayrollPaid');

  const SmsEventType(this.key);

  /// The name the templates API uses in its paths and answers.
  final String key;

  /// Reads the event from its number (the log) or its name (the templates).
  static SmsEventType? parse(Object? value) {
    if (value is String) {
      for (final event in values) {
        if (event.key == value) return event;
      }
      return null;
    }
    return _byIndex(values, value);
  }

  /// SMS the client checks the cash desk by: only a manager may switch them off, and the text must
  /// keep the receipt link (`api/sms-templates.md`, "SMS о деньгах через кассу").
  bool get isCashDesk =>
      this == walletTopUp ||
      this == walletWithdraw ||
      this == walletReversal ||
      this == payrollPaid;
}
