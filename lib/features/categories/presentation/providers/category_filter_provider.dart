import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../transactions/domain/models/transaction_type.dart';
import '../../domain/models/category_filter.dart';
import '../../domain/models/financial_category.dart';
import 'category_provider.dart';

final categoryFilterProvider =
    NotifierProvider<CategoryFilterNotifier, CategoryFilter>(
      CategoryFilterNotifier.new,
    );

class CategoryFilterNotifier extends Notifier<CategoryFilter> {
  @override
  CategoryFilter build() {
    ref.watch(currentUserProvider.select((user) => user?.id));

    return const CategoryFilter();
  }

  void setType(TransactionType? type) {
    state = state.copyWith(type: type, clearType: type == null);
  }

  void setSearch(String search) {
    state = state.copyWith(search: search);
  }

  void clearFilters() {
    state = const CategoryFilter();
  }
}

final filteredCategoriesProvider =
    Provider.autoDispose<AsyncValue<List<FinancialCategory>>>((ref) {
      final categories = ref.watch(visibleCategoriesProvider);
      final filter = ref.watch(categoryFilterProvider);

      return categories.whenData((items) {
        final search = filter.search.trim().toLowerCase();

        final result = items.where((category) {
          if (filter.type != null && category.type != filter.type) {
            return false;
          }

          if (search.isNotEmpty &&
              !category.name.toLowerCase().contains(search)) {
            return false;
          }

          return true;
        }).toList();

        result.sort((a, b) {
          final comparison = a.name.toLowerCase().compareTo(
            b.name.toLowerCase(),
          );

          if (comparison != 0) {
            return comparison;
          }

          return a.id.compareTo(b.id);
        });

        return List<FinancialCategory>.unmodifiable(result);
      });
    });
