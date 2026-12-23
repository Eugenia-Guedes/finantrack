import 'transaction_period.dart';
import 'transaction_sort_order.dart';
import 'transaction_type.dart';

class TransactionFilter {
  final TransactionType? type;
  final String? categoryId;
  final DateTime? startDate;
  final DateTime? endDate;
  final String search;
  final int? minAmountInCents;
  final int? maxAmountInCents;
  final TransactionPeriod period;
  final TransactionSortOrder sortOrder;

  const TransactionFilter({
    this.type,
    this.categoryId,
    this.startDate,
    this.endDate,
    this.search = '',
    this.minAmountInCents,
    this.maxAmountInCents,
    this.period = TransactionPeriod.all,
    this.sortOrder = TransactionSortOrder.newest,
  });

  bool get hasDateFilter => startDate != null || endDate != null;

  bool get hasAmountFilter =>
      minAmountInCents != null || maxAmountInCents != null;

  bool get hasCustomSort => sortOrder != TransactionSortOrder.newest;

  int get activeFilterCount {
    var count = 0;

    if (type != null) count++;
    if (categoryId != null) count++;
    if (hasDateFilter) count++;
    if (search.trim().isNotEmpty) count++;
    if (hasAmountFilter) count++;

    return count;
  }

  bool get hasActiveFilters => activeFilterCount > 0;

  bool get hasCustomConfiguration => hasActiveFilters || hasCustomSort;

  TransactionFilter copyWith({
    TransactionType? type,
    String? categoryId,
    DateTime? startDate,
    DateTime? endDate,
    String? search,
    int? minAmountInCents,
    int? maxAmountInCents,
    TransactionPeriod? period,
    TransactionSortOrder? sortOrder,
    bool clearType = false,
    bool clearCategory = false,
    bool clearStartDate = false,
    bool clearEndDate = false,
    bool clearMinAmount = false,
    bool clearMaxAmount = false,
  }) {
    return TransactionFilter(
      type: clearType ? null : type ?? this.type,
      categoryId: clearCategory ? null : categoryId ?? this.categoryId,
      startDate: clearStartDate ? null : startDate ?? this.startDate,
      endDate: clearEndDate ? null : endDate ?? this.endDate,
      search: search ?? this.search,
      minAmountInCents: clearMinAmount
          ? null
          : minAmountInCents ?? this.minAmountInCents,
      maxAmountInCents: clearMaxAmount
          ? null
          : maxAmountInCents ?? this.maxAmountInCents,
      period: period ?? this.period,
      sortOrder: sortOrder ?? this.sortOrder,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is TransactionFilter &&
            type == other.type &&
            categoryId == other.categoryId &&
            startDate == other.startDate &&
            endDate == other.endDate &&
            search == other.search &&
            minAmountInCents == other.minAmountInCents &&
            maxAmountInCents == other.maxAmountInCents &&
            period == other.period &&
            sortOrder == other.sortOrder;
  }

  @override
  int get hashCode => Object.hash(
    type,
    categoryId,
    startDate,
    endDate,
    search,
    minAmountInCents,
    maxAmountInCents,
    period,
    sortOrder,
  );
}
