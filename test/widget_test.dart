import 'package:flutter_test/flutter_test.dart';
import 'package:internet_applications_project/core/formatter.dart';

void main() {
  group('Fmt', () {
    test('amount drops .00 for whole numbers', () {
      expect(Fmt.amount(150), '150');
      expect(Fmt.amount(150.0), '150');
    });

    test('amount keeps two decimals otherwise', () {
      expect(Fmt.amount(150.5), '150.50');
    });

    test('toNum parses ints, doubles and strings', () {
      expect(Fmt.toNum(7), 7);
      expect(Fmt.toNum('12.5'), 12.5);
      expect(Fmt.toNum(null), 0);
      expect(Fmt.toNum('abc'), 0);
    });
  });
}
