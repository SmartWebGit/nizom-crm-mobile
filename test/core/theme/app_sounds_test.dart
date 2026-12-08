import 'package:flutter_test/flutter_test.dart';
import 'package:nizom_crm_mobile/core/theme/app_sounds.dart';

void main() {
  tearDown(() => AppSounds.enabled = false);

  test('before init every sound is skipped, even when sounds are on', () {
    AppSounds.enabled = true;
    expect(AppSounds.success, returnsNormally);
    expect(AppSounds.error, returnsNormally);
    expect(AppSounds.warning, returnsNormally);
    expect(AppSounds.open, returnsNormally);
    expect(AppSounds.close, returnsNormally);
  });

  test('around passes the route result through, and its error too', () async {
    expect(await AppSounds.around(Future.value(42)), 42);
    expect(await AppSounds.around(Future<bool?>.value()), isNull);
    await expectLater(
      AppSounds.around(Future<int>.error(StateError('popped'))),
      throwsStateError,
    );
  });
}
