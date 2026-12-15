enum TransactionType { income, expense }

class RecentTransaction {
  final String id;
  final String description;
  final String category;
  final double amount;
  final DateTime date;
  final TransactionType type;

  const RecentTransaction({
    required this.id,
    required this.description,
    required this.category,
    required this.amount,
    required this.date,
    required this.type,
  });

  bool get isIncome => type == TransactionType.income;

  bool get isExpense => type == TransactionType.expense;
}
