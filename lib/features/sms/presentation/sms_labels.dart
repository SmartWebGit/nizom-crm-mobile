import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/theme/app_tones.dart';
import 'package:nizom_crm_mobile/features/sms/domain/sms_enums.dart';
import 'package:nizom_crm_mobile/features/sms/domain/sms_log.dart';
import 'package:nizom_crm_mobile/l10n/app_localizations.dart';

/// Texts, tones and icons of the SMS enums, in one place for every SMS screen. The server's own
/// phrases (`reason`, `eventName`) are never shown: everything is read from the codes.
extension SmsLogStatusLabel on SmsLogStatus {
  String label(AppLocalizations l10n) => switch (this) {
    SmsLogStatus.sent => l10n.smsStatusSent,
    SmsLogStatus.failed => l10n.smsStatusFailed,
    SmsLogStatus.blocked => l10n.smsStatusBlocked,
    SmsLogStatus.queued => l10n.smsStatusQueued,
    SmsLogStatus.skipped => l10n.smsStatusSkipped,
  };

  AppTone get tone => switch (this) {
    SmsLogStatus.sent => AppTone.success,
    SmsLogStatus.failed || SmsLogStatus.blocked => AppTone.error,
    SmsLogStatus.queued => AppTone.info,
    SmsLogStatus.skipped => AppTone.warning,
  };
}

extension SmsDeliveryStatusLabel on SmsDeliveryStatus {
  String label(AppLocalizations l10n) => switch (this) {
    SmsDeliveryStatus.pending => l10n.smsDeliveryPending,
    SmsDeliveryStatus.delivered => l10n.smsDeliveryDelivered,
    SmsDeliveryStatus.undelivered => l10n.smsDeliveryUndelivered,
    SmsDeliveryStatus.expired => l10n.smsDeliveryExpired,
    SmsDeliveryStatus.unknown => l10n.smsDeliveryUnknown,
  };

  AppTone get tone => switch (this) {
    SmsDeliveryStatus.delivered => AppTone.success,
    SmsDeliveryStatus.undelivered => AppTone.error,
    SmsDeliveryStatus.expired => AppTone.warning,
    SmsDeliveryStatus.pending || SmsDeliveryStatus.unknown => AppTone.neutral,
  };

  IconData get icon => switch (this) {
    SmsDeliveryStatus.delivered => LucideIcons.checkCheck,
    SmsDeliveryStatus.undelivered => LucideIcons.x,
    SmsDeliveryStatus.expired => LucideIcons.clock,
    SmsDeliveryStatus.pending => LucideIcons.arrowRight,
    SmsDeliveryStatus.unknown => LucideIcons.circleHelp,
  };

  /// Why it did not reach the phone; `null` once it did.
  String? why(AppLocalizations l10n) => switch (this) {
    SmsDeliveryStatus.delivered => null,
    SmsDeliveryStatus.pending => l10n.smsDeliveryWhyPending,
    SmsDeliveryStatus.undelivered => l10n.smsDeliveryWhyUndelivered,
    SmsDeliveryStatus.expired => l10n.smsDeliveryWhyExpired,
    SmsDeliveryStatus.unknown => l10n.smsDeliveryWhyUnknown,
  };
}

extension SmsSourceLabel on SmsSource {
  String label(AppLocalizations l10n) => switch (this) {
    SmsSource.auto => l10n.smsSourceAuto,
    SmsSource.manual => l10n.smsSourceManual,
    SmsSource.bulk => l10n.smsSourceBulk,
    SmsSource.test => l10n.smsSourceTest,
  };
}

extension SmsLedgerTypeLabel on SmsLedgerType {
  String label(AppLocalizations l10n) => switch (this) {
    SmsLedgerType.grant => l10n.smsLedgerGrant,
    SmsLedgerType.send => l10n.smsLedgerSend,
    SmsLedgerType.refund => l10n.smsLedgerRefund,
    SmsLedgerType.adminAdjust => l10n.smsLedgerAdjust,
  };
}

extension SmsRecipientTypeLabel on SmsRecipientType {
  String label(AppLocalizations l10n) => switch (this) {
    SmsRecipientType.phoneNumber => l10n.smsRecipientPhoneNumber,
    SmsRecipientType.student => l10n.smsRecipientStudent,
    SmsRecipientType.mentor => l10n.smsRecipientMentor,
    SmsRecipientType.employee => l10n.smsRecipientEmployee,
    SmsRecipientType.centerContact => l10n.smsRecipientCenterContact,
    SmsRecipientType.user => l10n.smsRecipientUser,
    SmsRecipientType.guardian => l10n.smsRecipientGuardian,
  };
}

extension SmsCampaignStatusLabel on SmsCampaignStatus {
  String label(AppLocalizations l10n) => switch (this) {
    SmsCampaignStatus.queued => l10n.smsCampaignStatusQueued,
    SmsCampaignStatus.sending => l10n.smsCampaignStatusSending,
    SmsCampaignStatus.completed => l10n.smsCampaignStatusCompleted,
    SmsCampaignStatus.cancelled => l10n.smsCampaignStatusCancelled,
    SmsCampaignStatus.scheduled => l10n.smsCampaignStatusScheduled,
  };

  AppTone get tone => switch (this) {
    SmsCampaignStatus.queued || SmsCampaignStatus.sending => AppTone.info,
    SmsCampaignStatus.completed => AppTone.success,
    SmsCampaignStatus.cancelled => AppTone.neutral,
    SmsCampaignStatus.scheduled => AppTone.warning,
  };
}

extension SmsAudienceTypeLabel on SmsAudienceType {
  String label(AppLocalizations l10n) => switch (this) {
    SmsAudienceType.allStudents => l10n.smsAudienceAllStudents,
    SmsAudienceType.groups => l10n.smsAudienceGroups,
    SmsAudienceType.clusterGroups => l10n.smsAudienceClusterGroups,
    SmsAudienceType.students => l10n.smsAudienceStudents,
    SmsAudienceType.debtors => l10n.smsAudienceDebtors,
    SmsAudienceType.employees => l10n.smsAudienceEmployees,
    SmsAudienceType.mentors => l10n.smsAudienceMentors,
    SmsAudienceType.phoneNumbers => l10n.smsAudiencePhoneNumbers,
  };
}

extension SmsAudienceRecipientsLabel on SmsAudienceRecipients {
  String label(AppLocalizations l10n) => switch (this) {
    SmsAudienceRecipients.students => l10n.smsRecipientsStudents,
    SmsAudienceRecipients.guardians => l10n.smsRecipientsGuardians,
    SmsAudienceRecipients.studentsAndGuardians => l10n.smsRecipientsBoth,
  };
}

extension SmsEventTypeLabel on SmsEventType {
  String label(AppLocalizations l10n) => switch (this) {
    SmsEventType.mentorWelcome => l10n.smsEventMentorWelcome,
    SmsEventType.studentWelcome => l10n.smsEventStudentWelcome,
    SmsEventType.employeeWelcome => l10n.smsEventEmployeeWelcome,
    SmsEventType.otp => l10n.smsEventOtp,
    SmsEventType.taskCriticalReminder => l10n.smsEventTaskCriticalReminder,
    SmsEventType.walletTopUp => l10n.smsEventWalletTopUp,
    SmsEventType.walletCharge => l10n.smsEventWalletCharge,
    SmsEventType.walletInsufficientFunds =>
      l10n.smsEventWalletInsufficientFunds,
    SmsEventType.walletCodeBackfill => l10n.smsEventWalletCodeBackfill,
    SmsEventType.tariffAssigned => l10n.smsEventTariffAssigned,
    SmsEventType.subscriptionGraceStarted =>
      l10n.smsEventSubscriptionGraceStarted,
    SmsEventType.subscriptionReadOnly => l10n.smsEventSubscriptionReadOnly,
    SmsEventType.smsBalanceLow => l10n.smsEventSmsBalanceLow,
    SmsEventType.smsBalanceExhausted => l10n.smsEventSmsBalanceExhausted,
    SmsEventType.subscriptionResumed => l10n.smsEventSubscriptionResumed,
    SmsEventType.custom => l10n.smsEventCustom,
    SmsEventType.walletWithdraw => l10n.smsEventWalletWithdraw,
    SmsEventType.walletReversal => l10n.smsEventWalletReversal,
    SmsEventType.payrollPaid => l10n.smsEventPayrollPaid,
  };

  /// When the SMS goes out, one line under the name.
  String hint(AppLocalizations l10n) => switch (this) {
    SmsEventType.mentorWelcome => l10n.smsEventMentorWelcomeHint,
    SmsEventType.studentWelcome => l10n.smsEventStudentWelcomeHint,
    SmsEventType.employeeWelcome => l10n.smsEventEmployeeWelcomeHint,
    SmsEventType.otp => l10n.smsEventOtpHint,
    SmsEventType.taskCriticalReminder => l10n.smsEventTaskCriticalReminderHint,
    SmsEventType.walletTopUp => l10n.smsEventWalletTopUpHint,
    SmsEventType.walletCharge => l10n.smsEventWalletChargeHint,
    SmsEventType.walletInsufficientFunds =>
      l10n.smsEventWalletInsufficientFundsHint,
    SmsEventType.walletCodeBackfill => l10n.smsEventWalletCodeBackfillHint,
    SmsEventType.tariffAssigned => l10n.smsEventTariffAssignedHint,
    SmsEventType.subscriptionGraceStarted =>
      l10n.smsEventSubscriptionGraceStartedHint,
    SmsEventType.subscriptionReadOnly => l10n.smsEventSubscriptionReadOnlyHint,
    SmsEventType.smsBalanceLow => l10n.smsEventSmsBalanceLowHint,
    SmsEventType.smsBalanceExhausted => l10n.smsEventSmsBalanceExhaustedHint,
    SmsEventType.subscriptionResumed => l10n.smsEventSubscriptionResumedHint,
    SmsEventType.custom => l10n.smsEventCustomHint,
    SmsEventType.walletWithdraw => l10n.smsEventWalletWithdrawHint,
    SmsEventType.walletReversal => l10n.smsEventWalletReversalHint,
    SmsEventType.payrollPaid => l10n.smsEventPayrollPaidHint,
  };
}

extension SmsLogReason on SmsLog {
  /// Why this SMS did not go, or is not gone yet; `null` once it was sent.
  String? reason(AppLocalizations l10n) => switch (status) {
    SmsLogStatus.sent => null,
    SmsLogStatus.queued => l10n.smsReasonQueued,
    SmsLogStatus.failed => l10n.smsReasonFailed,
    SmsLogStatus.blocked => l10n.smsReasonBlocked,
    SmsLogStatus.skipped => switch (skipReason) {
      SmsSkipReason.noPhone => l10n.smsReasonNoPhone,
      SmsSkipReason.eventDisabled => l10n.smsReasonEventDisabled,
      SmsSkipReason.legacyFlagOff => l10n.smsReasonLegacyFlagOff,
      SmsSkipReason.invalidPhone => l10n.smsReasonInvalidPhone,
      SmsSkipReason.cancelled => l10n.smsReasonCancelled,
      SmsSkipReason.demoCenter => l10n.smsReasonDemoCenter,
      null => null,
    },
  };

  /// Who got it: the name, else the phone, else the kind of recipient.
  String recipient(AppLocalizations l10n) =>
      recipientName ??
      (phoneNumber.isNotEmpty ? phoneNumber : null) ??
      recipientType?.label(l10n) ??
      l10n.smsLogNoPhone;
}
