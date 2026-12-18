import '../../../transactions/domain/models/transaction_type.dart';

class FinancialCategory {
  final String id;
  final String userId;
  final String name;
  final TransactionType type;
  final String icon;
  final String color;
  final bool isDefault;

  const FinancialCategory({
    required this.id,
    required this.userId,
    required this.name,
    required this.type,
    required this.icon,
    required this.color,
    this.isDefault = false,
  });

  bool get isIncome => type.isIncome;

  bool get isExpense => type.isExpense;

  factory FinancialCategory.fromJson(Map<String, dynamic> json) {
    return FinancialCategory(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      name: json['name'] as String,
      type: TransactionType.fromString(json['type'] as String),
      icon: json['icon'] as String,
      color: json['color'] as String,
      isDefault: json['is_default'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'name': name,
      'type': type.databaseValue,
      'icon': icon,
      'color': color,
      'is_default': isDefault,
    };
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is FinancialCategory &&
            id == other.id &&
            userId == other.userId &&
            name == other.name &&
            type == other.type &&
            icon == other.icon &&
            color == other.color &&
            isDefault == other.isDefault;
  }

  @override
  int get hashCode =>
      Object.hash(id, userId, name, type, icon, color, isDefault);
}
