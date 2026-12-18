import 'package:finantrack/features/transactions/domain/models/financial_transaction.dart';
import 'package:finantrack/features/transactions/domain/models/transaction_input.dart';
import 'package:finantrack/features/transactions/domain/models/transaction_type.dart';
import 'package:finantrack/features/transactions/domain/repositories/transaction_repository.dart';

class FakeTransactionRepository implements TransactionRepository {
  final List<FinancialTransaction> _transactions = [];

  String userId = 'test-user-001';

  bool shouldFail = false;

  Duration operationDelay = Duration.zero;

  int createCalls = 0;
  int updateCalls = 0;
  int deleteCalls = 0;
  int getCalls = 0;

  int _nextId = 1;

  List<FinancialTransaction> get transactions =>
      List.unmodifiable(_transactions);

  void seed(Iterable<FinancialTransaction> transactions) {
    _transactions
      ..clear()
      ..addAll(transactions);
  }

  Future<void> _simulateOperation() async {
    if (operationDelay != Duration.zero) {
      await Future<void>.delayed(operationDelay);
    }

    if (shouldFail) {
      throw Exception('Unexpected error');
    }
  }

  @override
  Future<List<FinancialTransaction>> getTransactions({
    TransactionType? type,
    String? categoryId,
    DateTime? startDate,
    DateTime? endDate,
    int limit = 50,
    int offset = 0,
  }) async {
    getCalls++;

    final ownerId = userId;

    await _simulateOperation();

    final result = _transactions.where((item) {
      if (item.userId != ownerId) {
        return false;
      }

      if (type != null && item.type != type) {
        return false;
      }

      if (categoryId != null && item.categoryId != categoryId) {
        return false;
      }

      final date = FinancialTransaction.formatDate(item.transactionDate);

      if (startDate != null &&
          date.compareTo(FinancialTransaction.formatDate(startDate)) < 0) {
        return false;
      }

      if (endDate != null &&
          date.compareTo(FinancialTransaction.formatDate(endDate)) > 0) {
        return false;
      }

      return true;
    }).toList();

    result.sort((a, b) {
      final dateComparison = b.transactionDate.compareTo(a.transactionDate);

      if (dateComparison != 0) {
        return dateComparison;
      }

      final createdComparison = b.createdAt.compareTo(a.createdAt);

      if (createdComparison != 0) {
        return createdComparison;
      }

      return b.id.compareTo(a.id);
    });

    return result.skip(offset).take(limit).toList(growable: false);
  }

  @override
  Future<FinancialTransaction?> getTransactionById(String id) async {
    final ownerId = userId;

    await _simulateOperation();

    for (final transaction in _transactions) {
      if (transaction.id == id && transaction.userId == ownerId) {
        return transaction;
      }
    }

    return null;
  }

  @override
  Future<FinancialTransaction> createTransaction(TransactionInput input) async {
    createCalls++;

    final ownerId = userId;

    await _simulateOperation();

    final now = DateTime.now().toUtc();

    final transaction = FinancialTransaction(
      id: 'fake-transaction-${_nextId++}',
      userId: ownerId,
      categoryId: input.categoryId,
      description: input.description.trim(),
      amountInCents: input.amountInCents,
      type: input.type,
      transactionDate: input.transactionDate,
      notes: _normalizeNotes(input.notes),
      createdAt: now,
      updatedAt: now,
    );

    _transactions.add(transaction);

    return transaction;
  }

  @override
  Future<FinancialTransaction> updateTransaction(
    String id,
    TransactionInput input,
  ) async {
    updateCalls++;

    final ownerId = userId;

    await _simulateOperation();

    final index = _transactions.indexWhere(
      (item) => item.id == id && item.userId == ownerId,
    );

    if (index == -1) {
      throw StateError('Transação não encontrada.');
    }

    final previous = _transactions[index];

    final updated = FinancialTransaction(
      id: previous.id,
      userId: previous.userId,
      categoryId: input.categoryId,
      description: input.description.trim(),
      amountInCents: input.amountInCents,
      type: input.type,
      transactionDate: input.transactionDate,
      notes: _normalizeNotes(input.notes),
      createdAt: previous.createdAt,
      updatedAt: DateTime.now().toUtc(),
    );

    _transactions[index] = updated;

    return updated;
  }

  @override
  Future<void> deleteTransaction(String id) async {
    deleteCalls++;

    final ownerId = userId;

    await _simulateOperation();

    final index = _transactions.indexWhere(
      (item) => item.id == id && item.userId == ownerId,
    );

    if (index == -1) {
      throw StateError('Transação não encontrada.');
    }

    _transactions.removeAt(index);
  }

  String? _normalizeNotes(String? notes) {
    final text = notes?.trim();

    return text == null || text.isEmpty ? null : text;
  }
}
