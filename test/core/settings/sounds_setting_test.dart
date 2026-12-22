import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nizom_crm_mobile/core/enums/sound_level.dart';
import 'package:nizom_crm_mobile/core/settings/settings_controller.dart';
import 'package:nizom_crm_mobile/core/sound/app_sound.dart';
import 'package:nizom_crm_mobile/core/sound/app_sounds.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../support/record_sounds.dart';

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
  TestWidgetsFlutterBinding.ensureInitialized();
  tearDown(() => AppSounds.level = SoundLevel.off);

  test('all sounds by default, and AppSounds knows it', () async {
    final (container, _) = await _container({});
    expect(container.read(soundsLevelProvider), SoundLevel.all);
    expect(AppSounds.level, SoundLevel.all);
  });

  test(
    'a saved level is read back; an unknown one falls back to all',
    () async {
      final (saved, _) = await _container({'sounds_level': 'important'});
      expect(saved.read(soundsLevelProvider), SoundLevel.important);

      final (unknown, _) = await _container({'sounds_level': 'loud'});
      expect(unknown.read(soundsLevelProvider), SoundLevel.all);
    },
  );

  test('setLevel saves the choice and tells AppSounds', () async {
    final (container, prefs) = await _container({});

    await container.read(soundsLevelProvider.notifier).setLevel(SoundLevel.off);

    expect(container.read(soundsLevelProvider), SoundLevel.off);
    expect(AppSounds.level, SoundLevel.off);
    expect(prefs.getString('sounds_level'), 'off');
  });

  test('a new level answers with an example of itself', () async {
    final played = recordSounds();
    final (container, _) = await _container({});
    final setting = container.read(soundsLevelProvider.notifier);

    await setting.setLevel(SoundLevel.important);
    await setting.setLevel(SoundLevel.off);
    expect(played, [AppSound.success]);

    await setting.setLevel(SoundLevel.all);
    expect(played, [AppSound.success, AppSound.on]);
  });
}
