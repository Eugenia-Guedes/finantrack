import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:finantrack/features/categories/presentation/providers/category_provider.dart';
import 'package:finantrack/features/transactions/presentation/providers/transaction_provider.dart';

import '../../domain/models/dashboard_data.dart';
import '../../domain/models/financial_summary.dart';
import '../../domain/models/monthly_balance.dart';
import '../../domain/models/category_expense.dart';
import '../../domain/models/recent_transaction.dart';
import '../../domain/services/dashboard_calculator.dart';

final dashboardReferenceDateProvider = Provider<DateTime>(
  (ref) => DateTime.now(),
);

final dashboardDataProvider = Provider.autoDispose<AsyncValue<DashboardData>>((
  ref,
) {
  final transactions = ref.watch(visibleTransactionsProvider);

  final categories = ref.watch(visibleCategoriesProvider);

  final referenceDate = ref.watch(dashboardReferenceDateProvider);

  if (transactions.isLoading || categories.isLoading) {
    return const AsyncLoading();
  }

  if (transactions.hasError) {
    return AsyncError(
      transactions.error!,
      transactions.stackTrace ?? StackTrace.current,
    );
  }

  if (categories.hasError) {
    return AsyncError(
      categories.error!,
      categories.stackTrace ?? StackTrace.current,
    );
  }

  return AsyncData(
    DashboardCalculator.calculate(
      transactions: transactions.requireValue,
      categories: categories.requireValue,
      referenceDate: referenceDate,
    ),
  );
});

final financialSummaryProvider = Provider.autoDispose<FinancialSummary>((ref) {
  final dashboard = ref.watch(dashboardDataProvider);

  return dashboard.asData?.value.summary ??
      const FinancialSummary(totalIncome: 0, totalExpenses: 0);
});

final monthlyBalancesProvider = Provider.autoDispose<List<MonthlyBalance>>((
  ref,
) {
  return ref.watch(dashboardDataProvider).asData?.value.monthlyBalances ??
      const <MonthlyBalance>[];
});

final categoryExpensesProvider = Provider.autoDispose<List<CategoryExpense>>((
  ref,
) {
  return ref.watch(dashboardDataProvider).asData?.value.categoryExpenses ??
      const <CategoryExpense>[];
});

final recentTransactionsProvider =
    Provider.autoDispose<List<RecentTransaction>>((ref) {
      return ref
              .watch(dashboardDataProvider)
              .asData
              ?.value
              .recentTransactions ??
          const <RecentTransaction>[];
    });
