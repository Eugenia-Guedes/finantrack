import 'package:flutter_test/flutter_test.dart';

import 'package:finantrack/features/categories/domain/models/category_filter.dart';
import 'package:finantrack/features/transactions/domain/models/transaction_type.dart';

void main() {
  group('CategoryFilter', () {
    test('starts without active filters', () {
      const filter = CategoryFilter();

      expect(filter.type, isNull);
      expect(filter.search, isEmpty);
      expect(filter.hasActiveFilters, isFalse);
    });

    test('detects active income filter', () {
      const filter = CategoryFilter(type: TransactionType.income);

      expect(filter.hasActiveFilters, isTrue);
    });

    test('detects active expense filter', () {
      const filter = CategoryFilter(type: TransactionType.expense);

      expect(filter.hasActiveFilters, isTrue);
    });

    test('detects active search filter', () {
      const filter = CategoryFilter(search: 'Academia');

      expect(filter.hasActiveFilters, isTrue);
    });

    test('ignores whitespace-only search', () {
      const filter = CategoryFilter(search: '   ');

      expect(filter.hasActiveFilters, isFalse);
    });

    test('copies transaction type', () {
      const filter = CategoryFilter();

      final result = filter.copyWith(type: TransactionType.income);

      expect(result.type, TransactionType.income);
    });

    test('copies search value', () {
      const filter = CategoryFilter();

      final result = filter.copyWith(search: 'Viagens');

      expect(result.search, 'Viagens');
    });

    test('preserves type when updating search', () {
      const filter = CategoryFilter(type: TransactionType.expense);

      final result = filter.copyWith(search: 'Viagens');

      expect(result.type, TransactionType.expense);
      expect(result.search, 'Viagens');
    });

    test('preserves search when updating type', () {
      const filter = CategoryFilter(search: 'Viagens');

      final result = filter.copyWith(type: TransactionType.expense);

      expect(result.search, 'Viagens');
    });

    test('clears type without clearing search', () {
      const filter = CategoryFilter(
        type: TransactionType.expense,
        search: 'Viagens',
      );

      final result = filter.copyWith(clearType: true);

      expect(result.type, isNull);
      expect(result.search, 'Viagens');
    });

    test('clears search without clearing type', () {
      const filter = CategoryFilter(
        type: TransactionType.expense,
        search: 'Viagens',
      );

      final result = filter.copyWith(search: '');

      expect(result.search, isEmpty);
      expect(result.type, TransactionType.expense);
    });

    test('equal filters have equal hash codes', () {
      const first = CategoryFilter(
        type: TransactionType.income,
        search: 'Salário',
      );

      const second = CategoryFilter(
        type: TransactionType.income,
        search: 'Salário',
      );

      expect(first, second);
      expect(first.hashCode, second.hashCode);
    });

    test('different types are not equal', () {
      const first = CategoryFilter(type: TransactionType.income);

      const second = CategoryFilter(type: TransactionType.expense);

      expect(first, isNot(second));
    });

    test('different searches are not equal', () {
      const first = CategoryFilter(search: 'Academia');
      const second = CategoryFilter(search: 'Viagens');

      expect(first, isNot(second));
    });
  });
}
