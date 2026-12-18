import 'financial_transaction.dart';
import 'transaction_type.dart';

class TransactionInput {
  final String categoryId;
  final String description;
  final int amountInCents;
  final TransactionType type;
  final DateTime transactionDate;
  final String? notes;

  const TransactionInput({
    required this.categoryId,
    required this.description,
    required this.amountInCents,
    required this.type,
    required this.transactionDate,
    this.notes,
  });

  double get amount => amountInCents / 100;

  factory TransactionInput.fromTransaction(FinancialTransaction transaction) {
    return TransactionInput(
      categoryId: transaction.categoryId,
      description: transaction.description,
      amountInCents: transaction.amountInCents,
      type: transaction.type,
      transactionDate: transaction.transactionDate,
      notes: transaction.notes,
    );
  }

  Map<String, dynamic> toJson() {
    final normalizedNotes = notes?.trim();

    return {
      'category_id': categoryId,
      'description': description.trim(),
      'amount': amount,
      'type': type.databaseValue,
      'transaction_date': FinancialTransaction.formatDate(transactionDate),
      'notes': normalizedNotes == null || normalizedNotes.isEmpty
          ? null
          : normalizedNotes,
    };
  }
}
