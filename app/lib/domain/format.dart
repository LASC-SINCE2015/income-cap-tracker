/// 金額の表示。
library;

/// 1234567 → "1,234,567円"
String yen(int value) => '${digits(value)}円';

/// 1234567 → "1,234,567"
String digits(int value) {
  final negative = value < 0;
  final s = value.abs().toString();
  final buf = StringBuffer();
  for (var i = 0; i < s.length; i++) {
    if (i > 0 && (s.length - i) % 3 == 0) buf.write(',');
    buf.write(s[i]);
  }
  return negative ? '-$buf' : buf.toString();
}

/// 1300000 → "130万円"、1235000 → "123.5万円"
String man(int value) {
  final v = value / 10000;
  final text = v == v.roundToDouble()
      ? v.round().toString()
      : v.toStringAsFixed(1).replaceAll(RegExp(r'0$'), '');
  return '$text万円';
}
