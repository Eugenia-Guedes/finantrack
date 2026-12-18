import 'financial_summary.dart';
import 'monthly_balance.dart';
import 'category_expense.dart';
import 'recent_transaction.dart';

class DashboardData {
  final FinancialSummary summary;
  final List<MonthlyBalance> monthlyBalances;
  final List<CategoryExpense> categoryExpenses;
  final List<RecentTransaction> recentTransactions;

  const DashboardData({
    required this.summary,
    required this.monthlyBalances,
    required this.categoryExpenses,
    required this.recentTransactions,
  });
}
