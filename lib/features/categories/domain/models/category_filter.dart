import '../../../transactions/domain/models/transaction_type.dart';

class CategoryFilter {
  final TransactionType? type;
  final String search;

  const CategoryFilter({this.type, this.search = ''});

  bool get hasActiveFilters => type != null || search.trim().isNotEmpty;

  CategoryFilter copyWith({
    TransactionType? type,
    String? search,
    bool clearType = false,
  }) {
    return CategoryFilter(
      type: clearType ? null : type ?? this.type,
      search: search ?? this.search,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is CategoryFilter && other.type == type && other.search == search;
  }

  @override
  int get hashCode => Object.hash(type, search);
}
