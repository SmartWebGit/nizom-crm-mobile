import 'date.dart';

/// Minimum characters required for past-edit reason.
const int pastEditReasonMin = 5;

/// Maximum characters allowed for past-edit reason.
const int pastEditReasonMax = 500;

/// Validation error kinds for past-edit rules.
enum PastEditError {
  /// The user does not have permission to edit past dates (requires `scheduleEditPast`).
  forbidden,

  /// Reason is shorter than [pastEditReasonMin] characters (excluding whitespace).
  reasonTooShort,

  /// Reason is longer than [pastEditReasonMax] characters.
  reasonTooLong,
}

/// Pure business rules for editing past schedule dates (`app/validations/pastEdit.ts`,
/// `app/hooks/usePastEditRules.ts`).
class PastEditRules {
  const PastEditRules({required this.canEditPast, this.forceReason = false});

  /// Whether the user holds `AppAction.scheduleEditPast` (SuperAdmin, Manager).
  final bool canEditPast;

  /// Whether the backend explicitly requested a reason even if the local form
  /// didn't detect a past date (`PAST_EDIT_REASON_REQUIRED`).
  final bool forceReason;

  /// Earliest date allowed for selection in a date picker.
  /// - If [canEditPast] is true, returns null (no restriction).
  /// - If [canEditPast] is false:
  ///     - If [currentDate] is in the past, returns [currentDate] (existing past date is preserved).
  ///     - Otherwise returns today's calendar date in Dushanbe.
  DateTime? minDateFor([Object? currentDate]) {
    if (canEditPast) return null;
    final current = parseDate(currentDate);
    final today = parseDate(dushanbeToday())!;
    if (current != null && isBeforeDushanbeToday(current)) {
      return DateTime(current.year, current.month, current.day);
    }
    return today;
  }

  /// Validates a date edit.
  /// [isPast]: whether the target date is in the past (e.g. `isBeforeDushanbeToday(date)`).
  /// [reason]: optional reason string provided by user.
  /// Returns null if valid, or [PastEditError] on failure.
  PastEditError? validate({required bool isPast, String? reason}) {
    if (isPast && !canEditPast) {
      return PastEditError.forbidden;
    }
    if (!canEditPast || !(isPast || forceReason)) {
      return null;
    }
    final length = reason?.trim().length ?? 0;
    if (length < pastEditReasonMin) {
      return PastEditError.reasonTooShort;
    }
    if (length > pastEditReasonMax) {
      return PastEditError.reasonTooLong;
    }
    return null;
  }

  /// Validates a date edit by passing the target date directly.
  PastEditError? validateDate({required Object? date, String? reason}) {
    return validate(isPast: isBeforeDushanbeToday(date), reason: reason);
  }
}
