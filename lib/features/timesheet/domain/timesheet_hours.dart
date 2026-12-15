/// Hours as a person reads them: `8` for 8.0 and `7.5` for 7.5 (the server may send either).
String formatHours(num value) =>
    value == value.roundToDouble() ? '${value.round()}' : '$value';
