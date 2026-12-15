import 'package:flutter_test/flutter_test.dart';

import 'package:finantrack/features/dashboard/domain/models/financial_summary.dart';

void main() {
  group('FinancialSummary', () {
    test('Calcula corretamente o saldo disponível', () {
      const summary = FinancialSummary(totalIncome: 7500, totalExpenses: 2650);

      expect(summary.balance, 4850);
    });

    test('Calcula corretamente a taxa de economia', () {
      const summary = FinancialSummary(totalIncome: 7500, totalExpenses: 2650);

      expect(summary.savingsRate, closeTo(64.6667, 0.001));
    });

    test('Calcula saldo negativo quando há mais despesas', () {
      const summary = FinancialSummary(totalIncome: 2000, totalExpenses: 3000);

      expect(summary.balance, -1000);
      expect(summary.savingsRate, -50);
    });

    test('Evita divisão por zero quando não há receitas', () {
      const summary = FinancialSummary(totalIncome: 0, totalExpenses: 500);

      expect(summary.balance, -500);
      expect(summary.savingsRate, 0);
    });

    test('Calcula saldo zero quando receitas e despesas são iguais', () {
      const summary = FinancialSummary(totalIncome: 3000, totalExpenses: 3000);

      expect(summary.balance, 0);
      expect(summary.savingsRate, 0);
    });

    test('Calcula economia de 100% quando não há despesas', () {
      const summary = FinancialSummary(totalIncome: 5000, totalExpenses: 0);

      expect(summary.balance, 5000);
      expect(summary.savingsRate, 100);
    });
  });
}
