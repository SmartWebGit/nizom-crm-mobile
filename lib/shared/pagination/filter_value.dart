import 'package:flutter_riverpod/flutter_riverpod.dart';

/// One chip of a list's filters: the picked value, `null` = "All". A list watches it and
/// reloads from page 1 when it changes:
///
/// ```dart
/// final mentorsGenderProvider =
///     NotifierProvider.autoDispose<FilterValue<Gender>, Gender?>(FilterValue.new);
/// ```
class FilterValue<T> extends Notifier<T?> {
  @override
  T? build() => null;

  void set(T? value) => state = value;
}
