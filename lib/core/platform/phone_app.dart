import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nizom_crm_mobile/core/utils/phone.dart';
import 'package:url_launcher/url_launcher.dart';

/// Where a chat with a number can be opened from the phone itself: its own SMS app (paid by the
/// phone's owner, not by the branch), WhatsApp or Telegram.
enum PhoneApp {
  sms,
  whatsApp,
  telegram;

  /// The link that opens a chat with [number] in this app.
  Uri link(String number) => switch (this) {
    PhoneApp.sms => Uri(scheme: 'sms', path: normalizePhone(number)),
    PhoneApp.whatsApp => Uri.https('wa.me', '/${internationalDigits(number)}'),
    PhoneApp.telegram => Uri.https('t.me', '/+${internationalDigits(number)}'),
  };
}

/// Opens a chat with [number] in [app]; `false` when the phone has nothing to open it with. The
/// person still writes and sends the message themselves.
typedef PhoneAppOpener = Future<bool> Function(PhoneApp app, String number);

Future<bool> _openApp(PhoneApp app, String number) async {
  try {
    return await launchUrl(
      app.link(number),
      mode: LaunchMode.externalApplication,
    );
  } on Object {
    return false;
  }
}

/// The opener, behind a provider so tests can write to nobody.
final phoneAppOpenerProvider = Provider<PhoneAppOpener>((ref) => _openApp);
