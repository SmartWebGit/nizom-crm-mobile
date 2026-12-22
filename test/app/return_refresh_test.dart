import 'package:flutter_test/flutter_test.dart';
import 'package:nizom_crm_mobile/app/return_refresh.dart';

void main() {
  test('only a long absence makes the screen stale, and only once', () {
    var now = DateTime(2026, 12, 22, 10);
    final refresh = ReturnRefresh(now: () => now);
    expect(refresh.takeStale(), isFalse);

    refresh.left();
    now = now.add(const Duration(seconds: 59));
    expect(refresh.takeStale(), isFalse);

    refresh.left();
    now = now.add(ReturnRefresh.away);
    expect(refresh.takeStale(online: false), isFalse);
    expect(refresh.takeStale(), isTrue);
    expect(refresh.takeStale(), isFalse);
  });
}
