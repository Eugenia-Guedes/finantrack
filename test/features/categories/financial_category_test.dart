import 'package:flutter_test/flutter_test.dart';

import 'package:finantrack/features/categories/domain/models/financial_category.dart';
import 'package:finantrack/features/transactions/domain/models/transaction_type.dart';

void main() {
  const category = FinancialCategory(
    id: 'category-001',
    userId: 'user-001',
    name: 'Alimentação',
    type: TransactionType.expense,
    icon: 'restaurant',
    color: '#3B82F6',
    isDefault: true,
  );

  final json = <String, dynamic>{
    'id': 'category-001',
    'user_id': 'user-001',
    'name': 'Alimentação',
    'type': 'expense',
    'icon': 'restaurant',
    'color': '#3B82F6',
    'is_default': true,
  };

  group('FinancialCategory', () {
    test('Cria uma categoria corretamente', () {
      expect(category.id, 'category-001');
      expect(category.userId, 'user-001');
      expect(category.name, 'Alimentação');
      expect(category.icon, 'restaurant');
      expect(category.color, '#3B82F6');
    });

    test('Identifica categoria de despesa', () {
      expect(category.isExpense, isTrue);
      expect(category.isIncome, isFalse);
    });

    test('Identifica categoria de receita', () {
      const incomeCategory = FinancialCategory(
        id: 'category-002',
        userId: 'user-001',
        name: 'Salário',
        type: TransactionType.income,
        icon: 'wallet',
        color: '#10B981',
      );

      expect(incomeCategory.isIncome, isTrue);
      expect(incomeCategory.isExpense, isFalse);
    });

    test('Identifica categoria padrão', () {
      expect(category.isDefault, isTrue);
    });

    test('Converte JSON em categoria', () {
      final result = FinancialCategory.fromJson(json);

      expect(result, category);
    });

    test('Converte categoria em JSON', () {
      expect(category.toJson(), json);
    });

    test('Utiliza false quando is_default está ausente', () {
      final data = Map<String, dynamic>.from(json)..remove('is_default');

      final result = FinancialCategory.fromJson(data);

      expect(result.isDefault, isFalse);
    });

    test('Rejeita tipo de categoria inválido', () {
      final data = {...json, 'type': 'invalid'};

      expect(() => FinancialCategory.fromJson(data), throwsFormatException);
    });

    test('Categorias equivalentes possuem igualdade', () {
      final result = FinancialCategory.fromJson(json);

      expect(result == category, isTrue);
      expect(result.hashCode, category.hashCode);
    });

    test('Categorias diferentes não são iguais', () {
      final result = FinancialCategory.fromJson({
        ...json,
        'id': 'category-999',
      });

      expect(result == category, isFalse);
    });
  });
}
