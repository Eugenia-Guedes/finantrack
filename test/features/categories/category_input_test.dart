import 'package:flutter_test/flutter_test.dart';

import 'package:finantrack/features/categories/domain/models/category_input.dart';
import 'package:finantrack/features/categories/domain/models/financial_category.dart';
import 'package:finantrack/features/transactions/domain/models/transaction_type.dart';

void main() {
  const input = CategoryInput(
    name: 'Academia',
    type: TransactionType.expense,
    icon: 'fitness_center',
    color: '#8B5CF6',
  );

  group('CategoryInput', () {
    test('01 - deve criar uma entrada de categoria', () {
      expect(input.name, 'Academia');
      expect(input.type, TransactionType.expense);
      expect(input.icon, 'fitness_center');
      expect(input.color, '#8B5CF6');
    });

    test('02 - deve criar uma categoria de receita', () {
      const income = CategoryInput(
        name: 'Comissões',
        type: TransactionType.income,
        icon: 'payments',
        color: '#10B981',
      );

      expect(income.type, TransactionType.income);
      expect(income.toInsertJson()['type'], 'income');
    });

    test('03 - deve criar entrada a partir de FinancialCategory', () {
      const category = FinancialCategory(
        id: 'category-001',
        userId: 'user-001',
        name: 'Alimentação',
        type: TransactionType.expense,
        icon: 'restaurant',
        color: '#3B82F6',
        isDefault: true,
      );

      final result = CategoryInput.fromCategory(category);

      expect(result.name, category.name);
      expect(result.type, category.type);
      expect(result.icon, category.icon);
      expect(result.color, category.color);
    });

    test('04 - deve serializar corretamente para cadastro', () {
      expect(input.toInsertJson(), {
        'name': 'Academia',
        'type': 'expense',
        'icon': 'fitness_center',
        'color': '#8B5CF6',
      });
    });

    test('05 - deve serializar corretamente para edição', () {
      expect(input.toUpdateJson(), {
        'name': 'Academia',
        'icon': 'fitness_center',
        'color': '#8B5CF6',
      });
    });

    test('06 - deve remover espaços externos do nome', () {
      const result = CategoryInput(
        name: '  Academia  ',
        type: TransactionType.expense,
        icon: 'fitness_center',
        color: '#8B5CF6',
      );

      expect(result.toInsertJson()['name'], 'Academia');
      expect(result.toUpdateJson()['name'], 'Academia');
    });

    test('07 - deve remover espaços externos do ícone', () {
      const result = CategoryInput(
        name: 'Academia',
        type: TransactionType.expense,
        icon: '  fitness_center  ',
        color: '#8B5CF6',
      );

      expect(result.toInsertJson()['icon'], 'fitness_center');
      expect(result.toUpdateJson()['icon'], 'fitness_center');
    });

    test('08 - deve normalizar a cor para maiúsculas', () {
      const result = CategoryInput(
        name: 'Academia',
        type: TransactionType.expense,
        icon: 'fitness_center',
        color: '#8b5cf6',
      );

      expect(result.toInsertJson()['color'], '#8B5CF6');
      expect(result.toUpdateJson()['color'], '#8B5CF6');
    });

    test('09 - deve remover espaços externos da cor', () {
      const result = CategoryInput(
        name: 'Academia',
        type: TransactionType.expense,
        icon: 'fitness_center',
        color: '  #8b5cf6  ',
      );

      expect(result.toInsertJson()['color'], '#8B5CF6');
      expect(result.toUpdateJson()['color'], '#8B5CF6');
    });

    test('10 - não deve incluir campos protegidos no cadastro', () {
      final json = input.toInsertJson();

      expect(json.containsKey('id'), isFalse);
      expect(json.containsKey('user_id'), isFalse);
      expect(json.containsKey('is_default'), isFalse);
      expect(json.containsKey('created_at'), isFalse);
      expect(json.containsKey('updated_at'), isFalse);
    });

    test('11 - não deve permitir alteração do tipo na edição', () {
      final json = input.toUpdateJson();

      expect(json.containsKey('type'), isFalse);
    });

    test('12 - não deve incluir campos protegidos na edição', () {
      final json = input.toUpdateJson();

      expect(json.containsKey('id'), isFalse);
      expect(json.containsKey('user_id'), isFalse);
      expect(json.containsKey('is_default'), isFalse);
      expect(json.containsKey('created_at'), isFalse);
      expect(json.containsKey('updated_at'), isFalse);
    });

    test('13 - deve incluir somente os campos permitidos', () {
      expect(input.toInsertJson().length, 4);
      expect(input.toUpdateJson().length, 3);
    });

    test('14 - deve preservar espaços internos do nome', () {
      const result = CategoryInput(
        name: '  Contas e serviços  ',
        type: TransactionType.expense,
        icon: 'receipt_long',
        color: '#6366F1',
      );

      expect(result.toInsertJson()['name'], 'Contas e serviços');
      expect(result.toUpdateJson()['name'], 'Contas e serviços');
    });

    test('15 - deve preservar os dados originais do modelo', () {
      const result = CategoryInput(
        name: '  Academia  ',
        type: TransactionType.expense,
        icon: 'fitness_center',
        color: '#8b5cf6',
      );

      result.toInsertJson();
      result.toUpdateJson();

      expect(result.name, '  Academia  ');
      expect(result.color, '#8b5cf6');
    });
  });
}
