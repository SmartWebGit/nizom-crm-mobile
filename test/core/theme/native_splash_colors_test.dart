import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/theme/app_theme.dart';

// The native launch screens are plain background (DESIGN.md, "Заставка"): the same color as the
// screen of the first Flutter frame, or the start blinks. Native files cannot read the theme, so
// these tests keep the copies in step with it.

const _android = 'android/app/src/main/res';
const _ios =
    'ios/Runner/Assets.xcassets/LaunchBackground.colorset/Contents.json';

/// `#RRGGBB`, the way the native files write a color.
String _hex(Color color) {
  final rgb = color.toARGB32() & 0xFFFFFF;
  return '#${rgb.toRadixString(16).padLeft(6, '0').toUpperCase()}';
}

/// The Android launch background in one resource folder.
String _androidColor(String folder) {
  final file = File('$_android/$folder/splash_background.xml');
  final match = RegExp('#[0-9A-F]{6}').firstMatch(file.readAsStringSync());
  return match!.group(0)!;
}

/// The iOS launch background, light then dark, in the order of the color set.
List<String> _iosColors() {
  final json = File(_ios).readAsStringSync();
  String channel(String name, int index) {
    final matches = RegExp('"$name" : "0x(..)"').allMatches(json);
    return matches.elementAt(index).group(1)!;
  }

  return [
    for (var i = 0; i < 2; i++)
      '#${channel('red', i)}${channel('green', i)}${channel('blue', i)}',
  ];
}

void main() {
  test('Android starts on the surface color of each theme', () {
    expect(_androidColor('values'), _hex(AppTheme.light.colorScheme.surface));
    expect(
      _androidColor('values-night'),
      _hex(AppTheme.dark.colorScheme.surface),
    );
  });

  test('iOS starts on the surface color of each theme', () {
    final expected = [
      _hex(AppTheme.light.colorScheme.surface),
      _hex(AppTheme.dark.colorScheme.surface),
    ];
    expect(_iosColors(), expected);
  });
}
