import '../../../transactions/domain/models/transaction_type.dart';
import '../models/financial_category.dart';

abstract class CategoryRepository {
  Future<List<FinancialCategory>> getCategories({TransactionType? type});

  Future<FinancialCategory?> getCategoryById(String id);
}
