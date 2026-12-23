import '../models/financial_transaction.dart';
import '../models/transaction_filter.dart';
import '../models/transaction_sort_order.dart';

class TransactionFilterService {
  const TransactionFilterService._();

  static List<FinancialTransaction> apply({
    required List<FinancialTransaction> transactions,
    required TransactionFilter filter,
    Map<String, String> categoryNames = const {},
  }) {
    final search = filter.search.trim().toLowerCase();

    final start = filter.startDate == null
        ? null
        : FinancialTransaction.formatDate(filter.startDate!);

    final end = filter.endDate == null
        ? null
        : FinancialTransaction.formatDate(filter.endDate!);

    final filtered = transactions.where((transaction) {
      if (filter.type != null && transaction.type != filter.type) {
        return false;
      }

      if (filter.categoryId != null &&
          transaction.categoryId != filter.categoryId) {
        return false;
      }

      final date = FinancialTransaction.formatDate(transaction.transactionDate);

      if (start != null && date.compareTo(start) < 0) {
        return false;
      }

      if (end != null && date.compareTo(end) > 0) {
        return false;
      }

      if (filter.minAmountInCents != null &&
          transaction.amountInCents < filter.minAmountInCents!) {
        return false;
      }

      if (filter.maxAmountInCents != null &&
          transaction.amountInCents > filter.maxAmountInCents!) {
        return false;
      }

      if (search.isNotEmpty) {
        final description = transaction.description.toLowerCase();

        final notes = transaction.notes?.toLowerCase() ?? '';

        final category =
            categoryNames[transaction.categoryId]?.toLowerCase() ?? '';

        if (!description.contains(search) &&
            !notes.contains(search) &&
            !category.contains(search)) {
          return false;
        }
      }

      return true;
    }).toList();

    filtered.sort((a, b) {
      return switch (filter.sortOrder) {
        TransactionSortOrder.newest => _compareNewest(a, b),
        TransactionSortOrder.oldest => _compareNewest(b, a),
        TransactionSortOrder.highestAmount => _compareAmount(
          a,
          b,
          descending: true,
        ),
        TransactionSortOrder.lowestAmount => _compareAmount(
          a,
          b,
          descending: false,
        ),
      };
    });

    return List.unmodifiable(filtered);
  }

  static int _compareNewest(FinancialTransaction a, FinancialTransaction b) {
    final dateComparison = b.transactionDate.compareTo(a.transactionDate);

    if (dateComparison != 0) {
      return dateComparison;
    }

    final createdComparison = b.createdAt.compareTo(a.createdAt);

    if (createdComparison != 0) {
      return createdComparison;
    }

    return b.id.compareTo(a.id);
  }

  static int _compareAmount(
    FinancialTransaction a,
    FinancialTransaction b, {
    required bool descending,
  }) {
    final comparison = descending
        ? b.amountInCents.compareTo(a.amountInCents)
        : a.amountInCents.compareTo(b.amountInCents);

    if (comparison != 0) {
      return comparison;
    }

    return _compareNewest(a, b);
  }
}
