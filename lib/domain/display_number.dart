/// Compact display only; stored values and comparisons retain full precision.
String displayNumber(double? value) {
  if (value == null || !value.isFinite || value == -999) return 'sin datos';
  final text = value.toStringAsFixed(2).replaceFirst(RegExp(r'\.?0+$'), '');
  return text == '-0' ? '0' : text;
}
