import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/settings/settings_controller.dart';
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
  test('a new phone has no language chosen yet', () async {
    final (container, _) = await _container({});
    expect(container.read(languageChosenProvider), isFalse);
  });

  test('a language saved before counts as chosen', () async {
    final (container, _) = await _container({'locale': 'en'});
    expect(container.read(languageChosenProvider), isTrue);
    expect(container.read(localeProvider).languageCode, 'en');
  });

  test('preview shows a language but saves nothing', () async {
    final (container, prefs) = await _container({});

    container.read(localeProvider.notifier).preview(const Locale('tg'));

    expect(container.read(localeProvider).languageCode, 'tg');
    expect(container.read(languageChosenProvider), isFalse);
    expect(prefs.getString('locale'), isNull);
  });

  test('setLocale saves the language and marks it chosen', () async {
    final (container, prefs) = await _container({});

    await container.read(localeProvider.notifier).setLocale(const Locale('en'));

    expect(container.read(languageChosenProvider), isTrue);
    expect(prefs.getString('locale'), 'en');
  });
}
