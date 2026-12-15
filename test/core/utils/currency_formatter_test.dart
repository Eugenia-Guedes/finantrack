import 'package:flutter_test/flutter_test.dart';

import 'package:finantrack/core/utils/currency_formatter.dart';

void main() {
  String normalize(String value) {
    return value.replaceAll('\u00A0', ' ').replaceAll('\u202F', ' ');
  }

  group('CurrencyFormatter', () {
    test('Formata valores em reais', () {
      expect(normalize(CurrencyFormatter.format(4850)), 'R\$ 4.850,00');
    });

    test('Formata valores com centavos', () {
      expect(normalize(CurrencyFormatter.format(150.50)), 'R\$ 150,50');
    });

    test('Formata valores iguais a zero', () {
      expect(normalize(CurrencyFormatter.format(0)), 'R\$ 0,00');
    });

    test('Formata valores negativos', () {
      final result = normalize(CurrencyFormatter.format(-100));

      expect(result, contains('100,00'));
      expect(result, contains('-'));
      expect(result, contains('R\$'));
    });

    test('Formata valores acima de um milhão', () {
      expect(normalize(CurrencyFormatter.format(1000000)), 'R\$ 1.000.000,00');
    });
  });
}
