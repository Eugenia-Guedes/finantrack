import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/models/category_summary.dart';
import 'category_provider.dart';

final categorySummaryProvider =
    Provider.autoDispose<AsyncValue<CategorySummary>>((ref) {
      final categories = ref.watch(visibleCategoriesProvider);

      return categories.whenData(CategorySummary.fromCategories);
    });
