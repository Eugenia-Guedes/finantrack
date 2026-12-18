class FinancialSummary {
  final double totalIncome;
  final double totalExpenses;
  final double? accumulatedBalance;

  const FinancialSummary({
    required this.totalIncome,
    required this.totalExpenses,
    this.accumulatedBalance,
  });

  double get monthlyBalance => totalIncome - totalExpenses;

  double get balance => accumulatedBalance ?? monthlyBalance;

  double get savingsRate {
    if (totalIncome <= 0) return 0;

    return (monthlyBalance / totalIncome) * 100;
  }
}
