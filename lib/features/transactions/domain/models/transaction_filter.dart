import 'transaction_type.dart';

class TransactionFilter {
  final TransactionType? type;
  final String? categoryId;
  final DateTime? startDate;
  final DateTime? endDate;
  final String search;

  const TransactionFilter({
    this.type,
    this.categoryId,
    this.startDate,
    this.endDate,
    this.search = '',
  });

  bool get hasActiveFilters =>
      type != null ||
      categoryId != null ||
      startDate != null ||
      endDate != null ||
      search.trim().isNotEmpty;

  TransactionFilter copyWith({
    TransactionType? type,
    String? categoryId,
    DateTime? startDate,
    DateTime? endDate,
    String? search,
    bool clearType = false,
    bool clearCategory = false,
    bool clearStartDate = false,
    bool clearEndDate = false,
  }) {
    return TransactionFilter(
      type: clearType ? null : type ?? this.type,
      categoryId: clearCategory ? null : categoryId ?? this.categoryId,
      startDate: clearStartDate ? null : startDate ?? this.startDate,
      endDate: clearEndDate ? null : endDate ?? this.endDate,
      search: search ?? this.search,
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
            search == other.search;
  }

  @override
  int get hashCode => Object.hash(type, categoryId, startDate, endDate, search);
}
