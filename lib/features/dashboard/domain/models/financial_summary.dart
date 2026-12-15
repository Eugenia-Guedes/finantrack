class FinancialSummary {
  final double totalIncome;
  final double totalExpenses;

  const FinancialSummary({
    required this.totalIncome,
    required this.totalExpenses,
  });

  double get balance => totalIncome - totalExpenses;

  double get savingsRate {
    if (totalIncome <= 0) return 0;

    return (balance / totalIncome) * 100;
  }
}
