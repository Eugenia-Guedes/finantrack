import 'transaction_type.dart';

class FinancialTransaction {
  final String id;
  final String userId;
  final String categoryId;
  final String description;
  final int amountInCents;
  final TransactionType type;
  final DateTime transactionDate;
  final String? notes;
  final DateTime createdAt;
  final DateTime updatedAt;

  const FinancialTransaction({
    required this.id,
    required this.userId,
    required this.categoryId,
    required this.description,
    required this.amountInCents,
    required this.type,
    required this.transactionDate,
    this.notes,
    required this.createdAt,
    required this.updatedAt,
  });

  double get amount => amountInCents / 100;

  bool get isIncome => type.isIncome;

  bool get isExpense => type.isExpense;

  int get signedAmountInCents => isIncome ? amountInCents : -amountInCents;

  double get signedAmount => signedAmountInCents / 100;

  factory FinancialTransaction.fromJson(Map<String, dynamic> json) {
    return FinancialTransaction(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      categoryId: json['category_id'] as String,
      description: json['description'] as String,
      amountInCents: ((json['amount'] as num) * 100).round(),
      type: TransactionType.fromString(json['type'] as String),
      transactionDate: DateTime.parse(json['transaction_date'] as String),
      notes: json['notes'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'category_id': categoryId,
      'description': description,
      'amount': amount,
      'type': type.databaseValue,
      'transaction_date': formatDate(transactionDate),
      'notes': notes,
      'created_at': createdAt.toUtc().toIso8601String(),
      'updated_at': updatedAt.toUtc().toIso8601String(),
    };
  }

  static String formatDate(DateTime date) {
    final year = date.year.toString().padLeft(4, '0');
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');

    return '$year-$month-$day';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is FinancialTransaction &&
            id == other.id &&
            userId == other.userId &&
            categoryId == other.categoryId &&
            description == other.description &&
            amountInCents == other.amountInCents &&
            type == other.type &&
            transactionDate == other.transactionDate &&
            notes == other.notes &&
            createdAt == other.createdAt &&
            updatedAt == other.updatedAt;
  }

  @override
  int get hashCode => Object.hash(
    id,
    userId,
    categoryId,
    description,
    amountInCents,
    type,
    transactionDate,
    notes,
    createdAt,
    updatedAt,
  );
}
