class MonthlyBalance {
  final String month;
  final double income;
  final double expenses;

  const MonthlyBalance({
    required this.month,
    required this.income,
    required this.expenses,
  });

  double get balance => income - expenses;
}
