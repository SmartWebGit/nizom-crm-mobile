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
}
