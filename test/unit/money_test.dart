import 'package:flutter_test/flutter_test.dart';
import 'package:retail_shop/util/money.dart';

void main() {
  test('formats paise with Indian digit groups', () {
    expect(Money.format(12500000), '₹1,25,000.00');
    expect(Money.short(27500), '₹275');
    expect(Money.short(27550), '₹275.50');
    expect(Money.input(27505), '275.05');
  });

  test('parses typed amounts without floating point loss', () {
    expect(Money.parse('0.29'), 29);
    expect(Money.parse('1,250.5'), 125050);
    expect(Money.parse('₹ 12.'), 1200);
    for (final String bad in ['', '-5', '1.234', 'abc', '.5']) {
      expect(Money.parse(bad), isNull, reason: bad);
    }
  });

  test('quantity keeps three decimals and drops trailing zeros', () {
    expect(Quantity.format(1000), '1');
    expect(Quantity.format(10000), '10');
    expect(Quantity.format(1250), '1.25');
    expect(Quantity.parse('0.755'), 755);
    expect(Quantity.parse('-1'), isNull);
    expect(Quantity.parse('NaN'), isNull);
  });
}
