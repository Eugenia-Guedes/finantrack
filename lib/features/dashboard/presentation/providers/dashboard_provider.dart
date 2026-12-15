import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/dashboard_mock_data.dart';
import '../../domain/models/financial_summary.dart';
import '../../domain/models/monthly_balance.dart';
import '../../domain/models/category_expense.dart';
import '../../domain/models/recent_transaction.dart';

final financialSummaryProvider = Provider<FinancialSummary>((ref) {
  return DashboardMockData.summary;
});

final monthlyBalancesProvider = Provider<List<MonthlyBalance>>((ref) {
  return DashboardMockData.monthlyBalances;
});

final categoryExpensesProvider = Provider<List<CategoryExpense>>((ref) {
  return DashboardMockData.categoryExpenses;
});

final recentTransactionsProvider = Provider<List<RecentTransaction>>((ref) {
  return DashboardMockData.recentTransactions;
});
