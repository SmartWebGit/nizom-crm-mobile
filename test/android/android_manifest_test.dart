import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// The release build reads only the main manifest; debug and profile add INTERNET for hot reload,
/// so a missing permission shows up only in release ("no connection" on every request).
void main() {
  test('the main Android manifest asks for the network', () {
    final manifest = File('android/app/src/main/AndroidManifest.xml')
        .readAsStringSync();
    expect(
      manifest,
      contains('<uses-permission android:name="android.permission.INTERNET"/>'),
    );
  });

  test('the main Android manifest declares VIEW queries for tel, sms and https', () {
    final manifest = File('android/app/src/main/AndroidManifest.xml')
        .readAsStringSync();
    for (final scheme in ['tel', 'sms', 'https']) {
      final pattern = RegExp(
        '<intent>\\s*<action android:name="android\\.intent\\.action\\.VIEW"/>'
        '\\s*<data android:scheme="$scheme"/>\\s*</intent>',
      );
      expect(
        pattern.hasMatch(manifest),
        isTrue,
        reason: 'missing VIEW query intent for scheme "$scheme"',
      );
    }
  });

  test(
    'release signing validates key properties and blocks unsigned appbundles',
    () {
      final gradle = File('android/app/build.gradle.kts').readAsStringSync();
      expect(gradle, contains('key.properties'));
      expect(gradle, contains('create("release")'));
      expect(gradle, contains('GradleException'));
      expect(gradle, contains('storeFile'));
      expect(gradle, contains('isBundleReleaseTask'));
    },
  );
}
