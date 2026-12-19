import 'package:flutter_test/flutter_test.dart';
import 'package:project_atlas/core/utils/money_utils.dart';

void main() {
  group('MoneyUtils.parsePaise', () {
    test('parses rupees and paise exactly', () {
      expect(MoneyUtils.parsePaise('100'), 10000);
      expect(MoneyUtils.parsePaise('33.3'), 3330);
      expect(MoneyUtils.parsePaise('33.34'), 3334);
      expect(MoneyUtils.parsePaise('0.01'), 1);
      expect(MoneyUtils.parsePaise('0'), 0);
    });

    test('rejects invalid and over-precision amounts', () {
      expect(MoneyUtils.parsePaise(''), isNull);
      expect(MoneyUtils.parsePaise('-1'), isNull);
      expect(MoneyUtils.parsePaise('1.001'), isNull);
      expect(MoneyUtils.parsePaise('abc'), isNull);
    });
  });
}
