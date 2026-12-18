import '../models/financial_transaction.dart';
import '../models/transaction_input.dart';
import '../models/transaction_type.dart';

abstract class TransactionRepository {
  Future<List<FinancialTransaction>> getTransactions({
    TransactionType? type,
    String? categoryId,
    DateTime? startDate,
    DateTime? endDate,
    int limit = 50,
    int offset = 0,
  });

  Future<FinancialTransaction?> getTransactionById(String id);

  Future<FinancialTransaction> createTransaction(TransactionInput input);

  Future<FinancialTransaction> updateTransaction(
    String id,
    TransactionInput input,
  );

  Future<void> deleteTransaction(String id);
}
