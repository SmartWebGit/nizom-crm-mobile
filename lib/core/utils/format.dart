/// Money as the web shows it: `1 234 TJS`, `1 234,5 TJS` (non-breaking space between thousands, so
/// a number never wraps in the middle).
String formatTjs(num value) {
  final fixed = value.abs().toStringAsFixed(2);
  final parts = fixed.split('.');
  final integer = parts[0].replaceAllMapped(
    RegExp(r'\B(?=(\d{3})+(?!\d))'),
    (_) => ' ',
  );
  final fraction = parts[1].replaceFirst(RegExp(r'0+$'), '');
  final number = fraction.isEmpty ? integer : '$integer,$fraction';
  final sign = value < 0 ? '-' : '';
  return '$sign$number TJS';
}
