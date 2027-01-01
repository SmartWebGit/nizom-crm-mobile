import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Increments a counter for a shell branch path whenever the user taps the already-active tab at
/// the section's root screen, so that section's scrollable body can scroll smoothly back to top
/// (DESIGN.md, "Нижнее меню").
class SectionReselectNotifier extends Notifier<Map<String, int>> {
  @override
  Map<String, int> build() => const {};

  void trigger(String path) => state = {...state, path: (state[path] ?? 0) + 1};
}

final sectionReselectProvider =
    NotifierProvider<SectionReselectNotifier, Map<String, int>>(
      SectionReselectNotifier.new,
    );
