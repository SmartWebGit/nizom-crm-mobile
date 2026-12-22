import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Hands the sounds to the phone. Android plays them with `SoundEngine.kt`; iOS has no engine yet
/// (`ROADMAP.md`), there and in tests the app is simply silent. A failure is never the caller's
/// business: a sound that cannot be played is skipped.
class SoundEngine {
  @visibleForTesting
  static const channel = MethodChannel('nizom/sounds');

  bool _loaded = false;

  /// Loads the files into memory, so that a sound starts together with the touch.
  Future<void> load(List<String> assets) async {
    _loaded = await _call('load', assets);
  }

  /// Starts [asset] at [volume] (up to 1). [important]: not cut when too many sounds play at once.
  Future<void> play(
    String asset, {
    required double volume,
    required bool important,
  }) async {
    if (!_loaded) return;
    await _call('play', {
      'asset': asset,
      'volume': volume,
      'important': important,
    });
  }

  /// Whether the phone did it.
  Future<bool> _call(String method, Object arguments) async {
    try {
      await channel.invokeMethod<void>(method, arguments);
      return true;
    } on MissingPluginException {
      return false; // No engine on this platform.
    } on PlatformException catch (error) {
      debugPrint('SoundEngine: $method failed: $error');
      return false;
    }
  }
}
