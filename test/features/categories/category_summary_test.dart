import 'package:flutter_test/flutter_test.dart';

import 'package:finantrack/features/categories/domain/models/category_summary.dart';
import 'package:finantrack/features/categories/domain/models/financial_category.dart';
import 'package:finantrack/features/transactions/domain/models/transaction_type.dart';

void main() {
  const income = FinancialCategory(
    id: 'income-001',
    userId: 'user-001',
    name: 'Salário',
    type: TransactionType.income,
    icon: 'wallet',
    color: '#10B981',
    isDefault: true,
  );

  const expense = FinancialCategory(
    id: 'expense-001',
    userId: 'user-001',
    name: 'Alimentação',
    type: TransactionType.expense,
    icon: 'restaurant',
    color: '#3B82F6',
    isDefault: true,
  );

  const custom = FinancialCategory(
    id: 'custom-001',
    userId: 'user-001',
    name: 'Academia',
    type: TransactionType.expense,
    icon: 'fitness_center',
    color: '#8B5CF6',
  );

  group('CategorySummary', () {
    test('returns zero for empty categories', () {
      final summary = CategorySummary.fromCategories([]);

      expect(summary.totalCount, 0);
      expect(summary.incomeCount, 0);
      expect(summary.expenseCount, 0);
      expect(summary.defaultCount, 0);
      expect(summary.customCount, 0);
    });

    test('counts income categories', () {
      final summary = CategorySummary.fromCategories([income]);

      expect(summary.incomeCount, 1);
      expect(summary.expenseCount, 0);
    });

    test('counts expense categories', () {
      final summary = CategorySummary.fromCategories([expense, custom]);

      expect(summary.expenseCount, 2);
      expect(summary.incomeCount, 0);
    });

    test('counts default categories', () {
      final summary = CategorySummary.fromCategories([income, expense, custom]);

      expect(summary.defaultCount, 2);
    });

    test('counts custom categories', () {
      final summary = CategorySummary.fromCategories([income, expense, custom]);

      expect(summary.customCount, 1);
    });

    test('calculates total category count', () {
      final summary = CategorySummary.fromCategories([income, expense, custom]);

      expect(summary.totalCount, 3);
    });

    test('total equals income plus expenses', () {
      final summary = CategorySummary.fromCategories([income, expense, custom]);

      expect(summary.totalCount, summary.incomeCount + summary.expenseCount);
    });

    test('total equals default plus custom categories', () {
      final summary = CategorySummary.fromCategories([income, expense, custom]);

      expect(summary.totalCount, summary.defaultCount + summary.customCount);
    });

    test('supports iterable input', () {
      final categories = [
        income,
        expense,
        custom,
      ].where((category) => category.isExpense);

      final summary = CategorySummary.fromCategories(categories);

      expect(summary.totalCount, 2);
      expect(summary.expenseCount, 2);
      expect(summary.defaultCount, 1);
      expect(summary.customCount, 1);
    });
  });
}
