class Fmt {
  /// Accepts int, double or numeric String.
  static num toNum(dynamic v) {
    if (v is num) return v;
    return num.tryParse(v?.toString() ?? '') ?? 0;
  }

  /// 150 -> "150", 150.5 -> "150.50"
  static String amount(num v) =>
      v == v.roundToDouble() ? v.toInt().toString() : v.toStringAsFixed(2);
}
