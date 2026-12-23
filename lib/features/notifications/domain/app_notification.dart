import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/core/utils/json_readers.dart';
import 'package:nizom_crm_mobile/features/notifications/domain/notification_category.dart';

part 'app_notification.freezed.dart';
part 'app_notification.g.dart';

/// The kinds of notification the app draws or opens in its own way (`type` in
/// `nizom-docs/api/notifications.md`). Any other kind is still shown: title and text always come.
abstract final class NotificationTypes {
  static const transferredIn = 'StudentTransferredIn';
  static const transferredOut = 'StudentTransferredOut';
  static const betweenOwnGroups = 'StudentTransferredBetweenOwnGroups';
  static const studentsAdded = 'GroupStudentsAdded';
  static const studentLeft = 'GroupStudentLeft';
  static const lessonCancelled = 'LessonCancelled';
  static const substitutionAssigned = 'LessonSubstitutionAssigned';
  static const substitutionRemoved = 'LessonSubstitutionRemoved';
  static const adHocLessonAdded = 'AdHocLessonAdded';
  static const scheduleChanged = 'GroupScheduleChanged';
  static const unmarkedReminder = 'UnmarkedLessonsReminder';
  static const mentorAssigned = 'MentorAssignedToGroup';
  static const mentorRemoved = 'MentorRemovedFromGroup';
  static const payrollApproved = 'PayrollApproved';
  static const payrollPaid = 'PayrollPaid';
  static const payrollFine = 'PayrollFineAdded';

  // To the branch's staff.
  static const unmarkedDigest = 'UnmarkedLessonsDigest';
  static const moneyRefunded = 'CashMoneyRefunded';
  static const paymentReversed = 'CashPaymentReversed';
  static const newComplaint = 'CashNewComplaint';
  static const cashDigest = 'CashDailyDigest';
  static const candidateCreated = 'CandidateCreated';
  static const printFailed = 'PrintJobFailed';
  static const printerOffline = 'ReceiptPrinterOffline';
  static const smsBalanceLow = 'SmsBalanceLow';
  static const subscriptionGrace = 'SubscriptionGraceStarted';
  static const subscriptionReadOnly = 'SubscriptionReadOnly';

  // To a student (`nizom-docs/changes/2026-12-07-notifications-student.md`).
  static const studentWalletTopUp = 'StudentWalletTopUp';
  static const studentWalletCharged = 'StudentWalletCharged';
  static const studentWalletRefunded = 'StudentWalletRefunded';
  static const studentPaymentReversed = 'StudentPaymentReversed';
  static const studentInsufficientFunds = 'StudentInsufficientFunds';
  static const studentLessonCancelled = 'StudentLessonCancelled';
  static const studentAdHocLessonAdded = 'StudentAdHocLessonAdded';
  static const studentScheduleChanged = 'StudentGroupScheduleChanged';
  static const studentAbsent = 'StudentAbsent';
  static const studentLessonDigest = 'StudentLessonDigest';
  static const studentGroupStarted = 'StudentGroupStarted';
  static const studentGroupCompleted = 'StudentGroupCompleted';
  static const studentEnrolled = 'StudentEnrolled';
  static const studentGroupTransferred = 'StudentGroupTransferred';
  static const studentDiscountChanged = 'StudentDiscountChanged';

  /// The student's money kinds: they all open the wallet, whatever their link. A discount moves
  /// no money but changes what is left to pay.
  static const studentMoney = {
    studentWalletTopUp,
    studentWalletCharged,
    studentWalletRefunded,
    studentPaymentReversed,
    studentInsufficientFunds,
    studentDiscountChanged,
  };

  /// The student's lesson kinds: they open the student's schedule (the journal is the teacher's).
  static const studentLessons = {
    studentLessonCancelled,
    studentAdHocLessonAdded,
    studentScheduleChanged,
  };

  /// The student's own marks of a past lesson: they open the lesson's group ("My lessons").
  static const studentMarks = {studentAbsent, studentLessonDigest};

  /// The student's group news (started, finished, enrolled, moved): they open the group, a
  /// cluster cohort the "Groups" tab with its subjects.
  static const studentGroups = {
    studentGroupStarted,
    studentGroupCompleted,
    studentEnrolled,
    studentGroupTransferred,
  };
}

/// Where a notification leads (`data` of a notification): an entity and its id, plus string
/// `extra` keys (`groupId`, `date`, …). Empty when the notification leads nowhere.
@Freezed(toJson: false, fromJson: false)
abstract class NotificationLink with _$NotificationLink {
  const factory NotificationLink({
    String? entityType,
    int? entityId,
    @Default(<String, String>{}) Map<String, String> extra,
  }) = _NotificationLink;

  const NotificationLink._();

  /// `data` of the API, or `null`. Ids and `extra` values may come as numbers or strings.
  static NotificationLink? fromJson(Object? json) {
    if (json is! Map<String, dynamic>) return null;
    final extra = jsonObject(json['extra']);
    return NotificationLink(
      entityType: nonEmptyString(json['entityType']),
      entityId: looseInt(json['entityId']),
      extra: {
        if (extra != null)
          for (final MapEntry(:key, :value) in extra.entries)
            if (value != null && '$value'.isNotEmpty) key: '$value',
      },
    );
  }

  /// An `extra` key read as an id.
  int? extraId(String key) => looseInt(extra[key]);
}

/// One notification of the bell (`GET /api/notifications`): the same list on the web and in the
/// app, every role sees only their own. Texts come in the language of the request. The ids stay in
/// the model for actions and are never shown.
@Freezed(toJson: false)
abstract class AppNotification with _$AppNotification {
  const factory AppNotification({
    @JsonKey(defaultValue: 0) required int id,
    @JsonKey(fromJson: trimmedString) required String type,
    @JsonKey(fromJson: NotificationCategory.parse)
    required NotificationCategory category,
    @JsonKey(name: 'priority', fromJson: _isHigh) required bool isHigh,
    @JsonKey(fromJson: trimmedString) required String title,
    @JsonKey(fromJson: trimmedString) required String body,
    @JsonKey(name: 'data', fromJson: NotificationLink.fromJson)
    NotificationLink? link,
    @JsonKey(defaultValue: false) required bool isRead,
    @JsonKey(fromJson: nonEmptyString) String? centerName,

    /// Dushanbe wall clock.
    @JsonKey(fromJson: parseDate) DateTime? createdAt,
  }) = _AppNotification;

  const AppNotification._();

  factory AppNotification.fromJson(Map<String, dynamic> json) =>
      _$AppNotificationFromJson(json);

  AppNotification read() => copyWith(isRead: true);
}

bool _isHigh(Object? value) => value == 'High';
