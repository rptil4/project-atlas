class MoneyUtils {
  MoneyUtils._();

  /// Parse a rupee amount into paise without floating-point arithmetic.
  /// Only non-negative values with up to two decimal places are accepted.
  static int? parsePaise(String input) {
    final match = RegExp(r'^(\\d+)(?:\\.(\\d{1,2}))?$').firstMatch(input.trim());
    if (match == null) return null;
    final rupees = int.tryParse(match.group(1)!);
    if (rupees == null) return null;
    final fraction = (match.group(2) ?? '').padRight(2, '0');
    final paise = fraction.isEmpty ? 0 : int.parse(fraction);
    return rupees * 100 + paise;
  }

  static String formatRupees(num amount) => '₹' + amount.toStringAsFixed(2);
}
