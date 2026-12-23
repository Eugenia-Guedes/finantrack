import '../../../transactions/domain/models/transaction_type.dart';
import 'financial_category.dart';

class CategoryInput {
  final String name;
  final TransactionType type;
  final String icon;
  final String color;

  const CategoryInput({
    required this.name,
    required this.type,
    required this.icon,
    required this.color,
  });

  factory CategoryInput.fromCategory(FinancialCategory category) {
    return CategoryInput(
      name: category.name,
      type: category.type,
      icon: category.icon,
      color: category.color,
    );
  }

  Map<String, dynamic> toInsertJson() {
    return {
      'name': name.trim(),
      'type': type.databaseValue,
      'icon': icon.trim(),
      'color': color.trim().toUpperCase(),
    };
  }

  Map<String, dynamic> toUpdateJson() {
    return {
      'name': name.trim(),
      'icon': icon.trim(),
      'color': color.trim().toUpperCase(),
    };
  }
}
