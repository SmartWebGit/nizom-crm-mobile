import 'package:nizom_crm_mobile/core/utils/date.dart';

enum _Preset { today, yesterday, thisMonth, lastMonth, custom }

/// The periods the money screens offer on a phone: a day to check the till, a month to sum up,
/// or any days «from — to» the owner picks ([FinancePeriod.custom]). Days are counted by
/// Dushanbe, as the server counts them.
///
/// A class instead of an enum only to hold the picked days; the four quick picks stay constants
/// (`FinancePeriod.thisMonth`), and equal periods are `==`, so a provider can keep one as state.
class FinancePeriod {
  const FinancePeriod._(this._preset, [this._from, this._to]);

  /// Any days «from — to», both included, as plain calendar days. A start after the end swaps.
  factory FinancePeriod.custom({required DateTime from, required DateTime to}) {
    final start = DateTime(from.year, from.month, from.day);
    final end = DateTime(to.year, to.month, to.day);
    return end.isBefore(start)
        ? FinancePeriod._(_Preset.custom, end, start)
        : FinancePeriod._(_Preset.custom, start, end);
  }

  /// The days a link names (`?from=2026-12-05&to=2026-12-05`), as a quick pick when they are one
  /// ("Yesterday", "This month"); `null` when it names none.
  static FinancePeriod? fromLink({String? from, String? to}) {
    final start = parseDay(from);
    final end = parseDay(to) ?? start;
    if (start == null || end == null) return null;
    final days = FinancePeriod.custom(from: start, to: end);
    for (final pick in values) {
      if (pick.range() == days.range()) return pick;
    }
    return days;
  }

  static const today = FinancePeriod._(_Preset.today);
  static const yesterday = FinancePeriod._(_Preset.yesterday);
  static const thisMonth = FinancePeriod._(_Preset.thisMonth);
  static const lastMonth = FinancePeriod._(_Preset.lastMonth);

  /// The quick picks, in the order the filter shows them.
  static const values = [today, yesterday, thisMonth, lastMonth];

  final _Preset _preset;
  final DateTime? _from;
  final DateTime? _to;

  /// How many days the period has, both ends counted.
  int days([DateTime? now]) {
    final range = this.range(now);
    return DateTime.utc(range.to.year, range.to.month, range.to.day)
            .difference(
              DateTime.utc(range.from.year, range.from.month, range.from.day),
            )
            .inDays +
        1;
  }

  /// The owner picked the days (not one of the quick picks).
  bool get isCustom => _preset == _Preset.custom;

  /// The first and the last day of the period, both included, by Dushanbe's calendar.
  ({DateTime from, DateTime to}) range([DateTime? now]) {
    final clock = now ?? dushanbeNow();
    final day = DateTime(clock.year, clock.month, clock.day);
    return switch (_preset) {
      _Preset.today => (from: day, to: day),
      _Preset.yesterday => (
        from: DateTime(day.year, day.month, day.day - 1),
        to: DateTime(day.year, day.month, day.day - 1),
      ),
      _Preset.thisMonth => (from: DateTime(day.year, day.month), to: day),
      _Preset.lastMonth => (
        from: DateTime(day.year, day.month - 1),
        to: DateTime(day.year, day.month, 0),
      ),
      _Preset.custom => (from: _from!, to: _to!),
    };
  }

  @override
  bool operator ==(Object other) =>
      other is FinancePeriod &&
      other._preset == _preset &&
      other._from == _from &&
      other._to == _to;

  @override
  int get hashCode => Object.hash(_preset, _from, _to);
}
