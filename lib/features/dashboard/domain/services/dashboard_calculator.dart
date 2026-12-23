import 'package:finantrack/features/categories/domain/models/financial_category.dart';
import 'package:finantrack/features/transactions/domain/models/financial_transaction.dart';

import '../models/category_expense.dart';
import '../models/dashboard_data.dart';
import '../models/financial_summary.dart';
import '../models/monthly_balance.dart';
import '../models/recent_transaction.dart' as recent;

class DashboardCalculator {
  const DashboardCalculator._();

  static const _monthNames = [
    'Jan',
    'Fev',
    'Mar',
    'Abr',
    'Mai',
    'Jun',
    'Jul',
    'Ago',
    'Set',
    'Out',
    'Nov',
    'Dez',
  ];

  static DashboardData calculate({
    required List<FinancialTransaction> transactions,
    required List<FinancialCategory> categories,
    required DateTime referenceDate,
  }) {
    final categoryMap = {
      for (final category in categories) category.id: category,
    };

    final monthlyTransactions = transactions
        .where(
          (transaction) =>
              transaction.transactionDate.year == referenceDate.year &&
              transaction.transactionDate.month == referenceDate.month,
        )
        .toList();

    return DashboardData(
      summary: _calculateSummary(transactions, monthlyTransactions),
      monthlyBalances: _calculateMonthlyBalances(transactions, referenceDate),
      categoryExpenses: _calculateCategoryExpenses(
        monthlyTransactions,
        categoryMap,
      ),
      recentTransactions: _calculateRecentTransactions(
        transactions,
        categoryMap,
      ),
    );
  }

  static FinancialSummary _calculateSummary(
    List<FinancialTransaction> transactions,
    List<FinancialTransaction> monthlyTransactions,
  ) {
    var accumulatedBalance = 0;
    var monthlyIncome = 0;
    var monthlyExpenses = 0;

    for (final transaction in transactions) {
      accumulatedBalance += transaction.signedAmountInCents;
    }

    for (final transaction in monthlyTransactions) {
      if (transaction.isIncome) {
        monthlyIncome += transaction.amountInCents;
      } else {
        monthlyExpenses += transaction.amountInCents;
      }
    }

    return FinancialSummary(
      totalIncome: monthlyIncome / 100,
      totalExpenses: monthlyExpenses / 100,
      accumulatedBalance: accumulatedBalance / 100,
    );
  }

  static List<MonthlyBalance> _calculateMonthlyBalances(
    List<FinancialTransaction> transactions,
    DateTime referenceDate,
  ) {
    final balances = <MonthlyBalance>[];

    for (var offset = 5; offset >= 0; offset--) {
      final monthDate = DateTime(
        referenceDate.year,
        referenceDate.month - offset,
      );

      var income = 0;
      var expenses = 0;

      for (final transaction in transactions) {
        final date = transaction.transactionDate;

        if (date.year != monthDate.year || date.month != monthDate.month) {
          continue;
        }

        if (transaction.isIncome) {
          income += transaction.amountInCents;
        } else {
          expenses += transaction.amountInCents;
        }
      }

      balances.add(
        MonthlyBalance(
          month: _monthNames[monthDate.month - 1],
          income: income / 100,
          expenses: expenses / 100,
        ),
      );
    }

    return List.unmodifiable(balances);
  }

  static List<CategoryExpense> _calculateCategoryExpenses(
    List<FinancialTransaction> transactions,
    Map<String, FinancialCategory> categoryMap,
  ) {
    final totals = <String, int>{};

    for (final transaction in transactions) {
      if (!transaction.isExpense) {
        continue;
      }

      totals.update(
        transaction.categoryId,
        (value) => value + transaction.amountInCents,
        ifAbsent: () => transaction.amountInCents,
      );
    }

    final expenses = totals.entries.map((entry) {
      final category = categoryMap[entry.key];

      return CategoryExpense(
        name: category?.name ?? 'Categoria desconhecida',
        amount: entry.value / 100,
        colorValue: _parseColor(category?.color),
      );
    }).toList();

    expenses.sort((a, b) {
      final comparison = b.amount.compareTo(a.amount);

      if (comparison != 0) {
        return comparison;
      }

      return a.name.compareTo(b.name);
    });

    return List.unmodifiable(expenses);
  }

  static List<recent.RecentTransaction> _calculateRecentTransactions(
    List<FinancialTransaction> transactions,
    Map<String, FinancialCategory> categoryMap,
  ) {
    final sorted = [...transactions];

    sorted.sort((a, b) {
      final dateComparison = b.transactionDate.compareTo(a.transactionDate);

      if (dateComparison != 0) {
        return dateComparison;
      }

      final createdComparison = b.createdAt.compareTo(a.createdAt);

      if (createdComparison != 0) {
        return createdComparison;
      }

      return b.id.compareTo(a.id);
    });

    return List.unmodifiable(
      sorted.take(5).map((transaction) {
        final category = categoryMap[transaction.categoryId];

        return recent.RecentTransaction(
          id: transaction.id,
          description: transaction.description,
          category: category?.name ?? 'Categoria desconhecida',
          categoryIcon: category?.icon ?? 'category',
          categoryColor: category?.color ?? '#94A3B8',
          amount: transaction.amount,
          date: transaction.transactionDate,
          type: transaction.isIncome
              ? recent.TransactionType.income
              : recent.TransactionType.expense,
        );
      }),
    );
  }

  static int _parseColor(String? value) {
    if (value == null) {
      return 0xFF94A3B8;
    }

    final normalized = value.replaceFirst('#', '');

    if (!RegExp(r'^[0-9a-fA-F]{6}$').hasMatch(normalized)) {
      return 0xFF94A3B8;
    }

    final parsed = int.tryParse(normalized, radix: 16);

    if (parsed == null) {
      return 0xFF94A3B8;
    }

    return 0xFF000000 | parsed;
  }
}
