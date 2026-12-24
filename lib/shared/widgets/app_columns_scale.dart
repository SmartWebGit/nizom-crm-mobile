import 'dart:math' as math;

/// A part of a column: which series it is and its figure, always over zero.
typedef ColumnPart = (int series, num value);

/// The two sides of a mirrored column, each from the line of zero outwards. A figure under zero (a
/// payment of yesterday was cancelled today) is money that went the other way: it stands on the
/// other side, in its own colour.
({List<ColumnPart> up, List<ColumnPart> down}) mirroredSides(List<num> column) {
  final [came, went] = column;
  return (
    up: [if (came > 0) (0, came), if (went < 0) (1, -went)],
    down: [if (went > 0) (1, went), if (came < 0) (0, -came)],
  );
}

/// The one scale of an `AppColumnsChart`: the figure of its upper line and, when the second series
/// hangs under the line of zero, the figure of the lower one.
class AppColumnsScale {
  const AppColumnsScale({required this.top, this.bottom = 0});

  /// A scale the [columns] (figures per series) fit in: stacked on the line, or [mirrored], the
  /// first series over the line and the second under it.
  factory AppColumnsScale.fit(
    Iterable<List<num>> columns, {
    bool mirrored = false,
  }) {
    num highest(num Function(List<num> column) figure) =>
        columns.fold<num>(0, (max, column) => math.max(max, figure(column)));

    if (!mirrored) {
      return AppColumnsScale(
        top: roundTop(
          highest((column) => column.fold<num>(0, (sum, v) => sum + v)),
        ),
      );
    }
    num reach(List<ColumnPart> side) =>
        side.fold<num>(0, (sum, part) => sum + part.$2);
    final up = roundTop(highest((column) => reach(mirroredSides(column).up)));
    final down = roundTop(
      highest((column) => reach(mirroredSides(column).down)),
    );
    // The smaller side keeps a quarter of the other, so that its figure has where to stand.
    final least = roundTop(math.max(up, down) / 4);
    return AppColumnsScale(
      top: math.max(up, least),
      bottom: math.max(down, least),
    );
  }

  final num top;

  /// 0 for columns that only stand on the line.
  final num bottom;

  static const _mantissas = [1, 1.2, 1.6, 2, 2.4, 3, 4, 5, 6, 8, 10];

  bool get mirrored => bottom > 0;

  /// Where the line of zero is, as a share of the height from the top.
  double get zero => top / (top + bottom);

  /// The lines with their figures, from the top one: the half in the middle, or both ends around
  /// the line of zero.
  List<({double at, num value})> get marks => [
    (at: 0, value: top),
    mirrored ? (at: zero, value: 0) : (at: 0.5, value: _whole(top / 2)),
    (at: 1, value: bottom),
  ];

  /// A round figure not less than [max] with a round half.
  static num roundTop(num max) {
    if (max <= 0) return 2;
    if (max <= 10) return (max / 2).ceil() * 2;
    final power = math.pow(10, (math.log(max) / math.ln10).floor());
    for (final mantissa in _mantissas) {
      final top = mantissa * power;
      if (top >= max) return _whole(top);
    }
    return max;
  }

  static num _whole(num value) => value % 1 == 0 ? value.toInt() : value;

  @override
  bool operator ==(Object other) =>
      other is AppColumnsScale && other.top == top && other.bottom == bottom;

  @override
  int get hashCode => Object.hash(top, bottom);
}
