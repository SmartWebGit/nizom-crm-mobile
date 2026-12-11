import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nizom_crm_mobile/core/utils/phone.dart';
import 'package:url_launcher/url_launcher.dart';

/// Opens the phone's dialer with [number] typed in; `false` when the phone has nothing to call
/// with (a tablet without a SIM) or refused. The person still presses "Call" themselves.
typedef PhoneDialer = Future<bool> Function(String number);

Future<bool> _openDialer(String number) async {
  try {
    return await launchUrl(Uri(scheme: 'tel', path: normalizePhone(number)));
  } on Object {
    return false;
  }
}

/// The dialer, behind a provider so tests can ring nowhere.
final phoneDialerProvider = Provider<PhoneDialer>((ref) => _openDialer);
