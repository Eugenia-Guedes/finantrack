import 'package:flutter_test/flutter_test.dart';

import 'package:finantrack/features/transactions/domain/models/financial_transaction.dart';
import 'package:finantrack/features/transactions/domain/models/transaction_summary.dart';
import 'package:finantrack/features/transactions/domain/models/transaction_type.dart';

void main() {
  FinancialTransaction createTransaction({
    required int amountInCents,
    required TransactionType type,
  }) {
    return FinancialTransaction(
      id: 'transaction-001',
      userId: 'test-user-001',
      categoryId: 'category-001',
      description: 'Transação de teste',
      amountInCents: amountInCents,
      type: type,
      transactionDate: DateTime(2026, 12, 17),
      createdAt: DateTime.utc(2026, 12, 17),
      updatedAt: DateTime.utc(2026, 12, 17),
    );
  }

  group('TransactionSummary', () {
    test('Inicia com valores zerados', () {
      const summary = TransactionSummary();

      expect(summary.incomeInCents, 0);
      expect(summary.expensesInCents, 0);
      expect(summary.balanceInCents, 0);
      expect(summary.transactionCount, 0);
    });

    test('Calcula saldo positivo', () {
      const summary = TransactionSummary(
        incomeInCents: 750000,
        expensesInCents: 265000,
      );

      expect(summary.balanceInCents, 485000);
      expect(summary.hasPositiveBalance, isTrue);
    });

    test('Calcula saldo negativo', () {
      const summary = TransactionSummary(
        incomeInCents: 10000,
        expensesInCents: 20000,
      );

      expect(summary.balanceInCents, -10000);
      expect(summary.hasNegativeBalance, isTrue);
    });

    test('Identifica saldo igual a zero', () {
      const summary = TransactionSummary(
        incomeInCents: 10000,
        expensesInCents: 10000,
      );

      expect(summary.balanceInCents, 0);
      expect(summary.hasPositiveBalance, isFalse);
      expect(summary.hasNegativeBalance, isFalse);
    });

    test('Converte receitas em reais', () {
      const summary = TransactionSummary(incomeInCents: 750000);

      expect(summary.income, 7500);
    });

    test('Converte despesas em reais', () {
      const summary = TransactionSummary(expensesInCents: 265000);

      expect(summary.expenses, 2650);
    });

    test('Converte saldo em reais', () {
      const summary = TransactionSummary(
        incomeInCents: 750000,
        expensesInCents: 265000,
      );

      expect(summary.balance, 4850);
    });

    test('Calcula quantidade de transações', () {
      const summary = TransactionSummary(incomeCount: 2, expenseCount: 5);

      expect(summary.transactionCount, 7);
    });

    test('Calcula taxa de economia', () {
      const summary = TransactionSummary(
        incomeInCents: 100000,
        expensesInCents: 25000,
      );

      expect(summary.savingsRate, 75);
    });

    test('Retorna taxa zero quando não há receitas', () {
      const summary = TransactionSummary(expensesInCents: 10000);

      expect(summary.savingsRate, 0);
    });

    test('Calcula taxa de economia negativa', () {
      const summary = TransactionSummary(
        incomeInCents: 10000,
        expensesInCents: 15000,
      );

      expect(summary.savingsRate, -50);
    });

    test('Calcula resumo de lista vazia', () {
      final summary = TransactionSummary.fromTransactions([]);

      expect(summary.transactionCount, 0);
      expect(summary.balanceInCents, 0);
    });

    test('Calcula resumo de receitas e despesas', () {
      final summary = TransactionSummary.fromTransactions([
        createTransaction(amountInCents: 750000, type: TransactionType.income),
        createTransaction(amountInCents: 100000, type: TransactionType.expense),
        createTransaction(amountInCents: 165000, type: TransactionType.expense),
      ]);

      expect(summary.incomeInCents, 750000);
      expect(summary.expensesInCents, 265000);
      expect(summary.balanceInCents, 485000);
      expect(summary.incomeCount, 1);
      expect(summary.expenseCount, 2);
      expect(summary.transactionCount, 3);
    });

    test('Preserva precisão dos cálculos monetários', () {
      final summary = TransactionSummary.fromTransactions([
        createTransaction(amountInCents: 10, type: TransactionType.income),
        createTransaction(amountInCents: 20, type: TransactionType.income),
      ]);

      expect(summary.incomeInCents, 30);
      expect(summary.balanceInCents, 30);
    });
  });
}
