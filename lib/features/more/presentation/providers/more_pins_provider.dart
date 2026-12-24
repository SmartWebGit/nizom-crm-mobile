import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nizom_crm_mobile/core/settings/settings_controller.dart';

/// The lines of "More" the person keeps on top, by their paths, in the order they were pinned.
/// Saved on the phone; a path the role may not open is simply not shown.
final morePinsProvider = NotifierProvider<MorePins, List<String>>(MorePins.new);

class MorePins extends Notifier<List<String>> {
  static const _key = 'more_pinned';

  @override
  List<String> build() =>
      ref.read(sharedPreferencesProvider).getStringList(_key) ?? const [];

  /// Pins the line at [path], or lets it go back to its section.
  Future<void> toggle(String path) async {
    state = state.contains(path)
        ? [
            for (final pinned in state)
              if (pinned != path) pinned,
          ]
        : [...state, path];
    await ref.read(sharedPreferencesProvider).setStringList(_key, state);
  }
}
