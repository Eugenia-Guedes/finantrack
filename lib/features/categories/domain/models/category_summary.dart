import 'financial_category.dart';

class CategorySummary {
  final int incomeCount;
  final int expenseCount;
  final int defaultCount;
  final int customCount;

  const CategorySummary({
    required this.incomeCount,
    required this.expenseCount,
    required this.defaultCount,
    required this.customCount,
  });

  int get totalCount => incomeCount + expenseCount;

  factory CategorySummary.fromCategories(
    Iterable<FinancialCategory> categories,
  ) {
    var income = 0;
    var expense = 0;
    var defaults = 0;
    var custom = 0;

    for (final category in categories) {
      if (category.isIncome) {
        income++;
      } else {
        expense++;
      }

      if (category.isDefault) {
        defaults++;
      } else {
        custom++;
      }
    }

    return CategorySummary(
      incomeCount: income,
      expenseCount: expense,
      defaultCount: defaults,
      customCount: custom,
    );
  }
}
