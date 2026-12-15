import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:finantrack/features/dashboard/presentation/providers/dashboard_provider.dart';

void main() {
  late ProviderContainer container;

  setUp(() {
    container = ProviderContainer();
  });

  tearDown(() {
    container.dispose();
  });

  group('Dashboard Providers', () {
    test('Retorna o resumo financeiro corretamente', () {
      final summary = container.read(financialSummaryProvider);

      expect(summary.totalIncome, 7500);
      expect(summary.totalExpenses, 2650);
      expect(summary.balance, 4850);
    });

    test('Retorna seis meses de evolução financeira', () {
      final monthlyBalances = container.read(monthlyBalancesProvider);

      expect(monthlyBalances.length, 6);
      expect(monthlyBalances.last.month, 'Dez');
      expect(monthlyBalances.last.income, 7500);
    });

    test('Retorna quatro categorias de despesas', () {
      final categories = container.read(categoryExpensesProvider);

      expect(categories.length, 4);
    });

    test('Total das categorias corresponde às despesas', () {
      final categories = container.read(categoryExpensesProvider);

      final summary = container.read(financialSummaryProvider);

      final total = categories.fold<double>(
        0,
        (sum, category) => sum + category.amount,
      );

      expect(total, closeTo(summary.totalExpenses, 0.001));
    });

    test('Retorna cinco transações recentes', () {
      final transactions = container.read(recentTransactionsProvider);

      expect(transactions.length, 5);
      expect(transactions.first.description, 'Salário');
    });

    test('Transações estão ordenadas da mais recente para a mais antiga', () {
      final transactions = container.read(recentTransactionsProvider);

      for (var i = 0; i < transactions.length - 1; i++) {
        expect(
          transactions[i].date.isBefore(transactions[i + 1].date),
          isFalse,
        );
      }
    });
  });
}
