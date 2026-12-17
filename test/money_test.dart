import 'package:debt_book/core/money.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Money.parse', () {
    test('parses whole and fractional amounts exactly', () {
      expect(Money.parse('250'), 25000);
      expect(Money.parse('12.50'), 1250);
      expect(Money.parse('12,50'), 1250);
      expect(Money.parse('12.5'), 1250);
      expect(Money.parse('0.01'), 1);
      expect(Money.parse('0.29'), 29);
      expect(Money.parse('  12.50  '), 1250);
      expect(Money.parse('999999999.99'), 99999999999);
    });

    test('supports Arabic-Indic digits', () {
      expect(Money.parse('٢٥٠'), 25000);
      expect(Money.parse('١٢.٥٠'), 1250);
      expect(Money.parse('١٢,٥٠'), 1250);
    });

    test('rejects invalid, non-positive, and out-of-range amounts', () {
      for (final input in [
        '',
        '   ',
        '0',
        '0.00',
        '-50',
        '1,000',
        '1e5',
        '1e308',
        'Infinity',
        'NaN',
        '12.345',
        '0.001',
        '1000000000',
        '1.2.3',
        'abc',
      ]) {
        expect(Money.parse(input), isNull, reason: 'Input: "$input"');
      }
    });
  });

  group('Money.format', () {
    test('formats cents with two decimal places', () {
      expect(Money.format(25000), '250.00');
      expect(Money.format(1250), '12.50');
      expect(Money.format(1), '0.01');
      expect(Money.format(0), '0.00');
    });
  });
}
