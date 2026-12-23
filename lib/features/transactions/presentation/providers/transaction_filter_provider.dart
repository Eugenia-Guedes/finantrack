import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../auth/presentation/providers/auth_provider.dart';
import '../../domain/models/transaction_filter.dart';
import '../../domain/models/transaction_period.dart';
import '../../domain/models/transaction_sort_order.dart';
import '../../domain/models/transaction_type.dart';
import '../../domain/utils/transaction_validators.dart';

final transactionFilterReferenceDateProvider = Provider<DateTime>(
  (ref) => DateTime.now(),
);

final transactionFilterProvider =
    NotifierProvider<TransactionFilterNotifier, TransactionFilter>(
      TransactionFilterNotifier.new,
    );

class TransactionFilterNotifier extends Notifier<TransactionFilter> {
  @override
  TransactionFilter build() {
    ref.watch(currentUserProvider.select((user) => user?.id));

    return const TransactionFilter();
  }

  void setType(TransactionType? type) {
    state = state.copyWith(
      type: type,
      clearType: type == null,
      clearCategory: true,
    );
  }

  void setCategory(String? categoryId) {
    state = state.copyWith(
      categoryId: categoryId,
      clearCategory: categoryId == null,
    );
  }

  void setSearch(String search) {
    state = state.copyWith(search: search);
  }

  void setDateRange(DateTime? startDate, DateTime? endDate) {
    final start = startDate == null
        ? null
        : DateTime(startDate.year, startDate.month, startDate.day);

    final end = endDate == null
        ? null
        : DateTime(endDate.year, endDate.month, endDate.day);

    if (start != null && end != null && start.isAfter(end)) {
      throw ArgumentError('A data inicial não pode ser posterior à final.');
    }

    state = state.copyWith(
      startDate: start,
      endDate: end,
      clearStartDate: start == null,
      clearEndDate: end == null,
      period: start == null && end == null
          ? TransactionPeriod.all
          : TransactionPeriod.custom,
    );
  }

  void setPeriod(TransactionPeriod period) {
    final now = ref.read(transactionFilterReferenceDateProvider);

    final today = DateTime(now.year, now.month, now.day);

    DateTime? start;
    DateTime? end;

    switch (period) {
      case TransactionPeriod.all:
        clearDateRange();
        return;

      case TransactionPeriod.today:
        start = today;
        end = today;
        break;

      case TransactionPeriod.last7Days:
        start = DateTime(today.year, today.month, today.day - 6);
        end = today;
        break;

      case TransactionPeriod.last30Days:
        start = DateTime(today.year, today.month, today.day - 29);
        end = today;
        break;

      case TransactionPeriod.currentMonth:
        start = DateTime(today.year, today.month);
        end = DateTime(today.year, today.month + 1, 0);
        break;

      case TransactionPeriod.previousMonth:
        start = DateTime(today.year, today.month - 1);
        end = DateTime(today.year, today.month, 0);
        break;

      case TransactionPeriod.currentYear:
        start = DateTime(today.year, 1, 1);
        end = DateTime(today.year, 12, 31);
        break;

      case TransactionPeriod.custom:
        return;
    }

    state = state.copyWith(startDate: start, endDate: end, period: period);
  }

  void clearDateRange() {
    state = state.copyWith(
      clearStartDate: true,
      clearEndDate: true,
      period: TransactionPeriod.all,
    );
  }

  void setAmountRange(int? minAmountInCents, int? maxAmountInCents) {
    const maxAllowed = TransactionValidators.maxAmountInCents;

    if (minAmountInCents != null &&
        (minAmountInCents < 0 || minAmountInCents > maxAllowed)) {
      throw ArgumentError('O valor mínimo é inválido.');
    }

    if (maxAmountInCents != null &&
        (maxAmountInCents < 0 || maxAmountInCents > maxAllowed)) {
      throw ArgumentError('O valor máximo é inválido.');
    }

    if (minAmountInCents != null &&
        maxAmountInCents != null &&
        minAmountInCents > maxAmountInCents) {
      throw ArgumentError('O valor mínimo não pode ser maior que o máximo.');
    }

    state = state.copyWith(
      minAmountInCents: minAmountInCents,
      maxAmountInCents: maxAmountInCents,
      clearMinAmount: minAmountInCents == null,
      clearMaxAmount: maxAmountInCents == null,
    );
  }

  void clearAmountRange() {
    state = state.copyWith(clearMinAmount: true, clearMaxAmount: true);
  }

  void setSortOrder(TransactionSortOrder sortOrder) {
    state = state.copyWith(sortOrder: sortOrder);
  }

  void clearFilters() {
    state = const TransactionFilter();
  }
}
