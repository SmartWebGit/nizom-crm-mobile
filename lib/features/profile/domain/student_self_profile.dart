import 'package:nizom_crm_mobile/core/enums/gender.dart';
import 'package:nizom_crm_mobile/core/enums/payment_status.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';

class StudentGuardian {
  const StudentGuardian({
    required this.phoneNumber,
    required this.relation,
    this.id,
  });

  factory StudentGuardian.fromJson(Map<String, dynamic> json) {
    return StudentGuardian(
      id: (json['id'] as num?)?.toInt(),
      phoneNumber: json['phoneNumber'] as String? ?? '',
      relation: json['relation']?.toString() ?? 'Other',
    );
  }

  final int? id;
  final String phoneNumber;
  final String relation;
}

class StudentProfileDetail {
  const StudentProfileDetail({
    required this.id,
    required this.fullName,
    this.email,
    this.phone,
    this.address,
    this.birthday,
    this.gender,
    this.username,
    this.centerName,
    this.createdAt,
    this.guardians = const [],
  });

  factory StudentProfileDetail.fromJson(Map<String, dynamic> json) {
    final guardiansRaw = json['guardians'] as List<dynamic>? ?? const [];
    return StudentProfileDetail(
      id: (json['id'] as num?)?.toInt() ?? 0,
      fullName: json['fullName'] as String? ?? '',
      email: _nonEmpty(json['email']),
      phone: _nonEmpty(json['phone']),
      address: _nonEmpty(json['address']),
      birthday: parseBirthday(json['birthday']),
      gender: Gender.fromValue(json['gender']),
      username: _nonEmpty(json['username']),
      centerName: _nonEmpty(json['centerName']),
      createdAt: parseDate(json['createdAt']),
      guardians: guardiansRaw
          .whereType<Map<String, dynamic>>()
          .map(StudentGuardian.fromJson)
          .toList(),
    );
  }

  final int id;
  final String fullName;
  final String? email;
  final String? phone;
  final String? address;
  final DateTime? birthday;
  final Gender? gender;
  final String? username;
  final String? centerName;
  final DateTime? createdAt;
  final List<StudentGuardian> guardians;
}

class StudentStudySummary {
  const StudentStudySummary({
    this.attendanceRatePercent = 0,
    this.presentCount = 0,
    this.lateCount = 0,
    this.absentCount = 0,
    this.excusedCount = 0,
    this.averageGrade,
    this.scoredLessonsCount = 0,
    this.activeGroupsCount = 0,
    this.studyingSince,
  });

  factory StudentStudySummary.fromJson(Map<String, dynamic> json) {
    return StudentStudySummary(
      attendanceRatePercent: (json['attendanceRatePercent'] as num?) ?? 0,
      presentCount: (json['presentCount'] as num?)?.toInt() ?? 0,
      lateCount: (json['lateCount'] as num?)?.toInt() ?? 0,
      absentCount: (json['absentCount'] as num?)?.toInt() ?? 0,
      excusedCount: (json['excusedCount'] as num?)?.toInt() ?? 0,
      averageGrade: json['averageGrade'] as num?,
      scoredLessonsCount: (json['scoredLessonsCount'] as num?)?.toInt() ?? 0,
      activeGroupsCount: (json['activeGroupsCount'] as num?)?.toInt() ?? 0,
      studyingSince: parseDate(json['studyingSince']),
    );
  }

  final num attendanceRatePercent;
  final int presentCount;
  final int lateCount;
  final int absentCount;
  final int excusedCount;
  final num? averageGrade;
  final int scoredLessonsCount;
  final int activeGroupsCount;
  final DateTime? studyingSince;

  int get totalLessons => presentCount + lateCount + absentCount;
}

class StudentPaymentItem {
  const StudentPaymentItem({
    required this.groupName,
    required this.originalAmount,
    required this.discountAmount,
    required this.paidAmount,
    required this.balance,
    this.groupId,
    this.clusterGroupId,
    this.isCluster = false,
    this.dueDate,
    this.isOverdue = false,
  });

  factory StudentPaymentItem.fromJson(Map<String, dynamic> json) {
    return StudentPaymentItem(
      groupId: (json['groupId'] as num?)?.toInt(),
      clusterGroupId: (json['clusterGroupId'] as num?)?.toInt(),
      isCluster: json['isCluster'] as bool? ?? false,
      groupName: json['groupName'] as String? ?? '',
      originalAmount: (json['originalAmount'] as num?) ?? 0,
      discountAmount: (json['discountAmount'] as num?) ?? 0,
      paidAmount: (json['paidAmount'] as num?) ?? 0,
      balance: (json['balance'] as num?) ?? 0,
      dueDate: parseDate(json['dueDate']),
      isOverdue: json['isOverdue'] as bool? ?? false,
    );
  }

  final int? groupId;
  final int? clusterGroupId;
  final bool isCluster;
  final String groupName;
  final num originalAmount;
  final num discountAmount;
  final num paidAmount;
  final num balance;
  final DateTime? dueDate;
  final bool isOverdue;

  num get netAmount => originalAmount - discountAmount;
}

class StudentPaymentSummary {
  const StudentPaymentSummary({
    this.dueDate,
    this.isOverdue = false,
    this.previousDebt = 0,
    this.totalDue = 0,
    this.items = const [],
  });

  factory StudentPaymentSummary.fromJson(Map<String, dynamic> json) {
    final totals = json['totals'] as Map<String, dynamic>? ?? const {};
    final itemsRaw = json['items'] as List<dynamic>? ?? const [];
    return StudentPaymentSummary(
      dueDate: parseDate(json['dueDate']),
      isOverdue: totals['isOverdue'] as bool? ?? false,
      previousDebt: (json['previousDebt'] as num?) ?? 0,
      totalDue: (json['totalDue'] as num?) ?? 0,
      items: itemsRaw
          .whereType<Map<String, dynamic>>()
          .map(StudentPaymentItem.fromJson)
          .toList(),
    );
  }

  final DateTime? dueDate;
  final bool isOverdue;
  final num previousDebt;
  final num totalDue;
  final List<StudentPaymentItem> items;
}

class StudentUpcomingLesson {
  const StudentUpcomingLesson({
    required this.groupId,
    required this.groupName,
    required this.courseName,
    this.lessonId,
    this.date,
    this.startTime,
    this.endTime,
    this.isCluster = false,
    this.clusterGroupId,
    this.clusterGroupName,
    this.subjectName,
    this.classroomName,
    this.mentorName,
    this.isPlanned = false,
  });

  factory StudentUpcomingLesson.fromJson(Map<String, dynamic> json) {
    return StudentUpcomingLesson(
      lessonId: (json['lessonId'] as num?)?.toInt(),
      date: parseDate(json['date']),
      startTime: _nonEmpty(json['startTime']),
      endTime: _nonEmpty(json['endTime']),
      groupId: (json['groupId'] as num?)?.toInt() ?? 0,
      groupName: json['groupName'] as String? ?? '',
      courseName: json['courseName'] as String? ?? '',
      isCluster: json['isCluster'] as bool? ?? false,
      clusterGroupId: (json['clusterGroupId'] as num?)?.toInt(),
      clusterGroupName: _nonEmpty(json['clusterGroupName']),
      subjectName: _nonEmpty(json['subjectName']),
      classroomName: _nonEmpty(json['classroomName']),
      mentorName: _nonEmpty(json['mentorName']),
      isPlanned: json['isPlanned'] as bool? ?? false,
    );
  }

  final int? lessonId;
  final DateTime? date;
  final String? startTime;
  final String? endTime;
  final int groupId;
  final String groupName;
  final String courseName;
  final bool isCluster;
  final int? clusterGroupId;
  final String? clusterGroupName;
  final String? subjectName;
  final String? classroomName;
  final String? mentorName;
  final bool isPlanned;
}

class StudentGroupOverviewItem {
  const StudentGroupOverviewItem({
    required this.groupId,
    required this.groupName,
    required this.courseName,
    this.isActiveMembership = true,
    this.leaveDate,
    this.paymentStatus,
    this.averageScore = 0,
    this.attendanceRatePercent = 0,
    this.isCluster = false,
    this.clusterGroupId,
    this.clusterGroupName,
  });

  factory StudentGroupOverviewItem.fromJson(Map<String, dynamic> json) {
    return StudentGroupOverviewItem(
      groupId: (json['groupId'] as num?)?.toInt() ?? 0,
      groupName: json['groupName'] as String? ?? '',
      courseName: json['courseName'] as String? ?? '',
      isActiveMembership: json['isActiveMembership'] as bool? ?? true,
      leaveDate: parseDate(json['leaveDate'] ?? json['leftDate']),
      paymentStatus: PaymentStatus.fromValue(json['paymentStatus']),
      averageScore: (json['averageScore'] as num?) ?? 0,
      attendanceRatePercent: (json['attendanceRatePercent'] as num?) ?? 0,
      isCluster: json['isCluster'] as bool? ?? false,
      clusterGroupId: (json['clusterGroupId'] as num?)?.toInt(),
      clusterGroupName: _nonEmpty(json['clusterGroupName']),
    );
  }

  final int groupId;
  final String groupName;
  final String courseName;
  final bool isActiveMembership;
  final DateTime? leaveDate;

  final PaymentStatus? paymentStatus;
  final num averageScore;
  final num attendanceRatePercent;
  final bool isCluster;
  final int? clusterGroupId;
  final String? clusterGroupName;
}

class StudentWalletAccount {
  const StudentWalletAccount({
    required this.accountCode,
    required this.balance,
    this.isActive = true,
  });

  factory StudentWalletAccount.fromJson(Map<String, dynamic> json) {
    return StudentWalletAccount(
      accountCode: json['accountCode'] as String? ?? '',
      balance: (json['balance'] as num?) ?? 0,
      isActive: json['isActive'] as bool? ?? true,
    );
  }

  final String accountCode;
  final num balance;
  final bool isActive;
}

class StudentWalletLog {
  const StudentWalletLog({
    required this.id,
    required this.type,
    required this.typeKey,
    required this.amount,
    this.createdAt,
    this.note,
    this.receiptCode,
    this.isReversed = false,
    this.reversalReason,
  });

  factory StudentWalletLog.fromJson(Map<String, dynamic> json) {
    return StudentWalletLog(
      id: (json['id'] as num?)?.toInt() ?? 0,
      type: json['type'] as String? ?? '',
      typeKey: json['typeKey'] as String? ?? '',
      amount: (json['amount'] as num?) ?? 0,
      createdAt: parseDate(json['createdAt']),
      note: _nonEmpty(json['note']),
      receiptCode: _nonEmpty(json['receiptCode']),
      isReversed: json['isReversed'] as bool? ?? false,
      reversalReason: _nonEmpty(json['reversalReason']),
    );
  }

  final int id;
  final String type;
  final String typeKey;
  final num amount;
  final DateTime? createdAt;
  final String? note;
  final String? receiptCode;
  final bool isReversed;
  final String? reversalReason;
}

class StudentJournalComment {
  const StudentJournalComment({
    required this.id,
    required this.groupName,
    required this.comment,
    required this.commentCategory,
    required this.commentAuthorName,
    this.entryDate,
  });

  factory StudentJournalComment.fromJson(Map<String, dynamic> json) {
    return StudentJournalComment(
      id: (json['id'] as num?)?.toInt() ?? 0,
      groupName: json['groupName'] as String? ?? '',
      comment: json['comment'] as String? ?? '',
      commentCategory: (json['commentCategory'] as num?)?.toInt() ?? 0,
      entryDate: parseDate(json['entryDate']),
      commentAuthorName: json['commentAuthorName'] as String? ?? '',
    );
  }

  final int id;
  final String groupName;
  final String comment;
  final int commentCategory;
  final DateTime? entryDate;
  final String commentAuthorName;
}

class StudentSelfProfileData {
  const StudentSelfProfileData({
    this.student,
    this.summary = const StudentStudySummary(),
    this.paymentSummary,
    this.upcomingLessons = const [],
    this.currentGroups = const [],
    this.pastGroups = const [],
    this.wallet,
    this.walletLogs = const [],
    this.comments = const [],
  });

  final StudentProfileDetail? student;
  final StudentStudySummary summary;
  final StudentPaymentSummary? paymentSummary;
  final List<StudentUpcomingLesson> upcomingLessons;
  final List<StudentGroupOverviewItem> currentGroups;
  final List<StudentGroupOverviewItem> pastGroups;
  final StudentWalletAccount? wallet;
  final List<StudentWalletLog> walletLogs;
  final List<StudentJournalComment> comments;
}

String? _nonEmpty(Object? value) {
  if (value is! String) return null;
  return value.trim().isEmpty ? null : value.trim();
}
