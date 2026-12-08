import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nizom_crm_mobile/core/settings/settings_controller.dart';
import 'package:nizom_crm_mobile/core/theme/app_sounds.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<(ProviderContainer, SharedPreferences)> _container(
  Map<String, Object> saved,
) async {
  SharedPreferences.setMockInitialValues(saved);
  final prefs = await SharedPreferences.getInstance();
  final container = ProviderContainer(
    overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
  );
  addTearDown(container.dispose);
  return (container, prefs);
}

void main() {
  tearDown(() => AppSounds.enabled = false);

  test('sounds are on by default and AppSounds knows it', () async {
    final (container, _) = await _container({});
    expect(container.read(soundsEnabledProvider), isTrue);
    expect(AppSounds.enabled, isTrue);
  });

  test('a saved "off" stays off', () async {
    final (container, _) = await _container({'sounds_enabled': false});
    expect(container.read(soundsEnabledProvider), isFalse);
    expect(AppSounds.enabled, isFalse);
  });

  test('setEnabled saves the choice and tells AppSounds', () async {
    final (container, prefs) = await _container({});

    await container
        .read(soundsEnabledProvider.notifier)
        .setEnabled(enabled: false);

    expect(container.read(soundsEnabledProvider), isFalse);
    expect(AppSounds.enabled, isFalse);
    expect(prefs.getBool('sounds_enabled'), isFalse);
  });
}
