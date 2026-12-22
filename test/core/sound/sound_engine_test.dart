import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nizom_crm_mobile/core/sound/sound_engine.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  late List<MethodCall> calls;
  late SoundEngine engine;

  /// A phone that answers with [answer].
  void phone([Object? Function(MethodCall call)? answer]) =>
      messenger.setMockMethodCallHandler(SoundEngine.channel, (call) async {
        calls.add(call);
        return answer?.call(call);
      });

  Future<void> playTap() =>
      engine.play('tap.wav', volume: 0.5, important: false);

  setUp(() {
    calls = [];
    engine = SoundEngine();
  });
  tearDown(() => messenger.setMockMethodCallHandler(SoundEngine.channel, null));

  test('loads the files, then plays one with its volume', () async {
    phone();
    await engine.load(['tap.wav', 'error.wav']);
    await playTap();

    expect(calls.map((call) => call.method), ['load', 'play']);
    expect(calls.first.arguments, ['tap.wav', 'error.wav']);
    expect(calls.last.arguments, {
      'asset': 'tap.wav',
      'volume': 0.5,
      'important': false,
    });
  });

  test('before the files are loaded a sound is skipped', () async {
    phone();
    await playTap();
    expect(calls, isEmpty);
  });

  test('a phone without the engine (iOS) is silent, nothing fails', () async {
    await engine.load(['tap.wav']);
    phone();
    await playTap();
    expect(calls, isEmpty);
  });

  test('a sound the phone cannot play is skipped', () async {
    phone(
      (call) => call.method == 'play'
          ? throw PlatformException(code: 'error', message: 'no such file')
          : null,
    );
    await engine.load(['tap.wav']);
    await expectLater(playTap(), completes);
    expect(calls.last.method, 'play');
  });
}
