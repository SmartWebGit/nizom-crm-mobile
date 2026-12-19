import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nizom_crm_mobile/shared/selection/id_selection.dart';

final _provider = NotifierProvider.autoDispose
    .family<IdSelection, Set<int>?, int>(IdSelection.new);

/// The ticks of a list: off until "Select", then ticking, "all" and "cancel".
void main() {
  test('nothing is ticked outside selection mode', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    container.listen(_provider(1), (_, _) {});
    final selection = container.read(_provider(1).notifier);

    expect(container.read(_provider(1)), isNull);
    selection
      ..toggle(5)
      ..setAll([1, 2]);
    expect(container.read(_provider(1)), isNull);
  });

  test('ticks toggle, "all" replaces them, stop forgets them', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    container.listen(_provider(1), (_, _) {});
    container.listen(_provider(2), (_, _) {});
    final selection = container.read(_provider(1).notifier)..start();

    selection
      ..toggle(5)
      ..toggle(6)
      ..toggle(5);
    expect(container.read(_provider(1)), {6});
    selection.setAll([1, 2, 3]);
    expect(container.read(_provider(1)), {1, 2, 3});
    // Another list of the family is not touched.
    expect(container.read(_provider(2)), isNull);
    selection.stop();
    expect(container.read(_provider(1)), isNull);
  });
}
