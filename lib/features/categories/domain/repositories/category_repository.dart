import '../../../transactions/domain/models/transaction_type.dart';
import '../models/category_input.dart';
import '../models/financial_category.dart';

abstract class CategoryRepository {
  Future<List<FinancialCategory>> getCategories({TransactionType? type});

  Future<FinancialCategory?> getCategoryById(String id);

  Future<FinancialCategory> createCategory(CategoryInput input);

  Future<FinancialCategory> updateCategory(String id, CategoryInput input);

  Future<void> deleteCategory(String id);
}
