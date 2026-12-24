import 'package:flutter_test/flutter_test.dart';
import 'package:nizom_crm_mobile/core/platform/phone_app.dart';

void main() {
  test('every app gets the number in its own form', () {
    const number = '+992 90 000-01-23';
    expect('${PhoneApp.sms.link(number)}', 'sms:+992900000123');
    expect('${PhoneApp.whatsApp.link(number)}', 'https://wa.me/992900000123');
    expect('${PhoneApp.telegram.link(number)}', 'https://t.me/+992900000123');
  });

  test('a local number gets the country code for a messenger', () {
    expect(
      '${PhoneApp.whatsApp.link('900000123')}',
      'https://wa.me/992900000123',
    );
    // The phone's own SMS app knows its country.
    expect('${PhoneApp.sms.link('900000123')}', 'sms:900000123');
  });
}
