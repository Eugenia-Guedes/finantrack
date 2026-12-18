import 'package:flutter_test/flutter_test.dart';

import 'package:finantrack/features/dashboard/domain/services/chart_scale_calculator.dart';

void main() {
  group('ChartScaleCalculator - Escala padrão', () {
    test('Retorna escala padrão para lista vazia', () {
      final scale = ChartScaleCalculator.calculate([]);

      expect(scale.maxY, 100);
      expect(scale.interval, 25);
    });

    test('Retorna escala padrão para valores zerados', () {
      final scale = ChartScaleCalculator.calculate([0, 0, 0]);

      expect(scale.maxY, 100);
      expect(scale.interval, 25);
    });

    test('Ignora valores negativos', () {
      final scale = ChartScaleCalculator.calculate([-100, -500, -1000]);

      expect(scale.maxY, 100);
      expect(scale.interval, 25);
    });

    test('Ignora valores não finitos', () {
      final scale = ChartScaleCalculator.calculate([
        double.nan,
        double.infinity,
        double.negativeInfinity,
      ]);

      expect(scale.maxY, 100);
      expect(scale.interval, 25);
    });

    test('Considera valores válidos entre valores inválidos', () {
      final scale = ChartScaleCalculator.calculate([
        double.nan,
        -500,
        double.infinity,
        350,
      ]);

      expect(scale.maxY, 400);
      expect(scale.interval, 100);
    });
  });

  group('ChartScaleCalculator - Escala dinâmica', () {
    test('Suporta movimentação de um centavo', () {
      final scale = ChartScaleCalculator.calculate([0.01]);

      expect(scale.maxY, closeTo(0.01, 0.000001));
      expect(scale.interval, closeTo(0.01, 0.000001));
    });

    test('Suporta movimentações inferiores a um real', () {
      final scale = ChartScaleCalculator.calculate([0.15, 0.35, 0.75]);

      expect(scale.maxY, closeTo(0.8, 0.000001));
      expect(scale.interval, closeTo(0.2, 0.000001));
    });

    test('Calcula escala para movimentações de 80 reais', () {
      final scale = ChartScaleCalculator.calculate([80]);

      expect(scale.maxY, 80);
      expect(scale.interval, 20);
    });

    test('Calcula escala para movimentações de 350 reais', () {
      final scale = ChartScaleCalculator.calculate([100, 200, 350]);

      expect(scale.maxY, 400);
      expect(scale.interval, 100);
    });

    test('Calcula escala para movimentações de 1500 reais', () {
      final scale = ChartScaleCalculator.calculate([1500]);

      expect(scale.maxY, 1500);
      expect(scale.interval, 500);
    });

    test('Calcula escala para movimentações de 7500 reais', () {
      final scale = ChartScaleCalculator.calculate([7500, 400]);

      expect(scale.maxY, 8000);
      expect(scale.interval, 2000);
    });

    test('Calcula escala para movimentações de 50 mil reais', () {
      final scale = ChartScaleCalculator.calculate([50000]);

      expect(scale.maxY, 60000);
      expect(scale.interval, 20000);
    });

    test('Calcula escala para movimentações milionárias', () {
      final scale = ChartScaleCalculator.calculate([1000000]);

      expect(scale.maxY, 1000000);
      expect(scale.interval, 250000);
    });

    test('Utiliza o maior valor independentemente da ordem', () {
      final first = ChartScaleCalculator.calculate([100, 7500, 300]);

      final second = ChartScaleCalculator.calculate([7500, 300, 100]);

      expect(first.maxY, second.maxY);
      expect(first.interval, second.interval);
    });

    test('Mantém limite suficiente e intervalo positivo', () {
      const values = <double>[
        0.01,
        0.05,
        0.50,
        1,
        10,
        80,
        350,
        1500,
        7500,
        50000,
        1000000,
        1000000000,
      ];

      for (final value in values) {
        final scale = ChartScaleCalculator.calculate([value]);

        expect(
          scale.maxY,
          greaterThanOrEqualTo(value),
          reason: 'Limite insuficiente para $value',
        );

        expect(scale.interval, greaterThan(0));
        expect(scale.maxY.isFinite, isTrue);
        expect(scale.interval.isFinite, isTrue);
      }
    });
  });

  group('ChartScaleCalculator - Formatação do eixo', () {
    test('Formata zero', () {
      expect(ChartScaleCalculator.formatAxisValue(0), '0');
    });

    test('Formata valores inteiros', () {
      expect(ChartScaleCalculator.formatAxisValue(25), '25');
    });

    test('Formata valores decimais', () {
      expect(ChartScaleCalculator.formatAxisValue(12.5), '12,5');
    });

    test('Formata centavos', () {
      expect(ChartScaleCalculator.formatAxisValue(0.01), '0,01');
    });

    test('Formata centenas sem abreviação', () {
      expect(ChartScaleCalculator.formatAxisValue(500), '500');
    });

    test('Formata milhares', () {
      expect(ChartScaleCalculator.formatAxisValue(1000), '1 mil');
    });

    test('Formata milhares com casas decimais', () {
      expect(ChartScaleCalculator.formatAxisValue(2500), '2,5 mil');
    });

    test('Formata milhões', () {
      expect(ChartScaleCalculator.formatAxisValue(1500000), '1,5 mi');
    });

    test('Formata bilhões', () {
      expect(ChartScaleCalculator.formatAxisValue(2000000000), '2 bi');
    });

    test('Formata valores negativos', () {
      expect(ChartScaleCalculator.formatAxisValue(-2500), '-2,5 mil');
    });
  });
}
