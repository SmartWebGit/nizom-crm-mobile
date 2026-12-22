import 'package:nizom_crm_mobile/l10n/app_localizations.dart';

/// The text of a warning of a transfer preview; `null` for one this app does not know (codes are
/// never shown).
String? transferWarningText(AppLocalizations l10n, String code) =>
    switch (code) {
      'TARGET_NOT_STARTED' => l10n.transferWarnTargetNotStarted,
      'INSUFFICIENT_BALANCE' => l10n.transferWarnInsufficientBalance,
      'DAYS_BASED_CALCULATION' => l10n.transferWarnByDays,
      'LEGACY_COVER_CALCULATION' => l10n.transferWarnLegacyCover,
      'STUDENT_ALREADY_IN_TARGET' => l10n.transferWarnAlreadyInTarget,
      'STUDENT_NOT_IN_SOURCE' => l10n.transferWarnNotInSource,
      'TARGET_PERIOD_ALREADY_PAID' => l10n.transferWarnAlreadyPaid,
      'TARGET_PERIOD_HAS_INVOICE' => l10n.transferWarnHasInvoice,
      'DIFFERENT_COURSE' => l10n.transferWarnOtherCourse,
      'DISCOUNT_NOT_CARRIED_OTHER_COURSE' => l10n.transferWarnDiscountCourse,
      'DIFFERENT_CLUSTER' => l10n.transferWarnOtherCluster,
      'DISCOUNT_NOT_CARRIED_OTHER_CLUSTER' => l10n.transferWarnDiscountCluster,
      'TARGET_PAYMENT_NOT_DUE' => l10n.transferWarnPaymentNotDue,
      _ => null,
    };
