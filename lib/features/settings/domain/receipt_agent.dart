import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/core/utils/json_readers.dart';

/// A computer of the branch with the printing app (`GET /api/Center/receipt-agents`).
class ReceiptAgent {
  const ReceiptAgent({
    required this.id,
    required this.name,
    this.printerName,
    this.appVersion,
    this.lastSeenAt,
    this.isOnline = false,
  });

  factory ReceiptAgent.fromJson(Map<String, dynamic> json) => ReceiptAgent(
    id: looseInt(json['id']) ?? 0,
    name:
        nonEmptyString(json['name']) ??
        nonEmptyString(json['machineName']) ??
        '',
    printerName: nonEmptyString(json['printerName']),
    appVersion: nonEmptyString(json['appVersion']),
    lastSeenAt: parseDate(json['lastSeenAt']),
    isOnline: json['isOnline'] == true,
  );

  final int id;

  /// The name in the CRM (the computer's at first).
  final String name;

  /// The printer in Windows the app prints on.
  final String? printerName;
  final String? appVersion;
  final DateTime? lastSeenAt;

  /// The app was in touch within the last 90 seconds.
  final bool isOnline;
}

/// A one-time code to connect a new printer (`POST …/receipt-agents/pairing-code`).
class ReceiptPairingCode {
  const ReceiptPairingCode({required this.code, this.expiresAt});

  factory ReceiptPairingCode.fromJson(Map<String, dynamic> json) =>
      ReceiptPairingCode(
        code: trimmedString(json['code']),
        expiresAt: parseDate(json['expiresAt']),
      );

  final String code;
  final DateTime? expiresAt;
}
