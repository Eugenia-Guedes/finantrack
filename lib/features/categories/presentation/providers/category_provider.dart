import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/services/supabase_service.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../transactions/domain/models/transaction_type.dart';
import '../../data/repositories/supabase_category_repository.dart';
import '../../domain/models/financial_category.dart';
import '../../domain/repositories/category_repository.dart';

final categoryRepositoryProvider = Provider<CategoryRepository>((ref) {
  return SupabaseCategoryRepository(SupabaseService.client);
});

final categoriesProvider = FutureProvider.autoDispose<List<FinancialCategory>>((
  ref,
) async {
  final user = ref.watch(currentUserProvider);

  if (user == null) {
    return <FinancialCategory>[];
  }

  final repository = ref.watch(categoryRepositoryProvider);

  return repository.getCategories();
});

final visibleCategoriesProvider =
    Provider.autoDispose<AsyncValue<List<FinancialCategory>>>((ref) {
      final userId = ref.watch(currentUserProvider.select((user) => user?.id));

      if (userId == null) {
        return const AsyncData(<FinancialCategory>[]);
      }

      final categories = ref.watch(categoriesProvider);

      if (categories.isLoading) {
        return const AsyncLoading();
      }

      if (categories.hasError) {
        return AsyncError(
          categories.error!,
          categories.stackTrace ?? StackTrace.current,
        );
      }

      final items = categories.asData?.value ?? <FinancialCategory>[];

      return AsyncData(
        List.unmodifiable(items.where((category) => category.userId == userId)),
      );
    });

final categoriesByTypeProvider = Provider.autoDispose
    .family<AsyncValue<List<FinancialCategory>>, TransactionType>((ref, type) {
      final categories = ref.watch(visibleCategoriesProvider);

      return categories.whenData(
        (items) => items
            .where((category) => category.type == type)
            .toList(growable: false),
      );
    });
