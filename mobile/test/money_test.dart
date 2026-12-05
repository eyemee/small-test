import 'package:checkout_app/money.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('formats like the web checkout', () {
    expect(formatMoney(1338.5), r'$1,338.50');
    expect(formatMoney(133.85), r'$133.85');
    expect(formatMoney(1234567.891), r'$1,234,567.89');
    expect(formatMoney(0), r'$0.00');
  });
}
