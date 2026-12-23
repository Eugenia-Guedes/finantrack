enum TransactionType { income, expense }

class RecentTransaction {
  final String id;
  final String description;
  final String category;
  final double amount;
  final DateTime date;
  final TransactionType type;
  final String categoryIcon;
  final String categoryColor;

  const RecentTransaction({
    required this.id,
    required this.description,
    required this.category,
    required this.amount,
    required this.date,
    required this.type,
    this.categoryIcon = 'category',
    this.categoryColor = '#94A3B8',
  });

  bool get isIncome => type == TransactionType.income;

  bool get isExpense => type == TransactionType.expense;
}
