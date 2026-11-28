import 'dart:io';

import 'package:flutter/services.dart';

/// Loads the app's own fonts: the test font is much wider and says nothing about line breaks.
Future<void> loadAppFonts() async {
  await _load('Manrope', ['Manrope-Variable']);
  await _load('Onest', [
    for (final weight in ['Regular', 'Medium', 'SemiBold', 'Bold', 'ExtraBold'])
      'Onest-$weight',
  ]);
}

Future<void> _load(String family, List<String> files) async {
  final loader = FontLoader(family);
  for (final file in files) {
    final bytes = File('assets/fonts/$file.ttf').readAsBytesSync();
    loader.addFont(Future.value(ByteData.sublistView(bytes)));
  }
  await loader.load();
}
