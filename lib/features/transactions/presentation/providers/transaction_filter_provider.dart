import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../auth/presentation/providers/auth_provider.dart';
import '../../domain/models/transaction_filter.dart';
import '../../domain/models/transaction_type.dart';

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
    );
  }

  void clearDateRange() {
    state = state.copyWith(clearStartDate: true, clearEndDate: true);
  }

  void clearFilters() {
    state = const TransactionFilter();
  }
}
