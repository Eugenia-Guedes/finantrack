import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/models/transaction_summary.dart';
import 'transaction_provider.dart';

final transactionSummaryProvider =
    Provider.autoDispose<AsyncValue<TransactionSummary>>((ref) {
      return ref
          .watch(visibleTransactionsProvider)
          .whenData(TransactionSummary.fromTransactions);
    });

final filteredTransactionSummaryProvider =
    Provider.autoDispose<AsyncValue<TransactionSummary>>((ref) {
      return ref
          .watch(filteredTransactionsProvider)
          .whenData(TransactionSummary.fromTransactions);
    });

final monthlyTransactionSummaryProvider =
    Provider.autoDispose<AsyncValue<TransactionSummary>>((ref) {
      final transactions = ref.watch(visibleTransactionsProvider);

      final now = DateTime.now();

      return transactions.whenData((items) {
        final monthlyTransactions = items.where((transaction) {
          final date = transaction.transactionDate;

          return date.year == now.year && date.month == now.month;
        });

        return TransactionSummary.fromTransactions(monthlyTransactions);
      });
    });
