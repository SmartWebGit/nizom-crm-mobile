import 'package:nizom_crm_mobile/core/permissions/role.dart';

const int _visibleEdgeDigits = 2;

/// Normalizes a phone number by stripping only spaces, dashes, and parentheses,
/// keeping digits and an optional leading `+` intact (matches `app/validations/candidate.ts`).
/// Example: `+992 90 012-34-56` -> `+992900123456`, `900123456` -> `900123456`.
String normalizePhone(String raw) => raw.replaceAll(RegExp(r'[\s\-()]'), '');

/// The number as a messenger's link wants it: digits only, with the country's code. A local
/// nine-digit number is a Tajik one, as in `formatPhone`.
String internationalDigits(String raw) {
  final digits = raw.replaceAll(RegExp(r'\D'), '');
  return digits.length == 9 ? '992$digits' : digits;
}

/// Masks a phone number: keeping the first 2 and last 2 digits, replacing middle digits
/// with `*` while preserving non-digit characters (`+`, spaces, dashes).
/// Example: `+992900101004` -> `+99********04`.
String maskPhoneNumber(String phoneNumber) {
  final digitsOnly = phoneNumber.replaceAll(RegExp(r'\D'), '');
  final digitCount = digitsOnly.length;
  var digitIndex = 0;
  final buffer = StringBuffer();

  for (var i = 0; i < phoneNumber.length; i++) {
    final char = phoneNumber[i];
    if (RegExp(r'\d').hasMatch(char)) {
      final index = digitIndex++;
      final isEdge =
          index < _visibleEdgeDigits ||
          index >= digitCount - _visibleEdgeDigits;
      buffer.write(isEdge ? char : '*');
    } else {
      buffer.write(char);
    }
  }

  return buffer.toString();
}

/// Students may only see their own phone number in full — classmates' numbers are masked
/// for them (`+99********04`). Staff roles see numbers as-is.
/// Matches `app/lib/phone.ts` (`hidePhoneNumber`).
String hidePhoneNumber(
  String? phoneNumber, {
  required int? studentId,
  Role? currentRole,
  Object? currentUserId,
}) {
  if (phoneNumber == null || phoneNumber.trim().isEmpty) return '—';

  final currentUserIdStr = currentUserId?.toString();
  final isOwnNumber =
      currentUserIdStr != null &&
      studentId != null &&
      currentUserIdStr == studentId.toString();

  if (isOwnNumber) return phoneNumber;
  if (currentRole == Role.student) return maskPhoneNumber(phoneNumber);
  return phoneNumber;
}
