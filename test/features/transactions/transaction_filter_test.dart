import 'package:flutter_test/flutter_test.dart';

import 'package:finantrack/features/transactions/domain/models/transaction_filter.dart';
import 'package:finantrack/features/transactions/domain/models/transaction_type.dart';

void main() {
  group('TransactionFilter', () {
    test('Inicia sem filtros ativos', () {
      const filter = TransactionFilter();

      expect(filter.hasActiveFilters, isFalse);
    });

    test('Identifica filtro por tipo', () {
      const filter = TransactionFilter(type: TransactionType.income);

      expect(filter.hasActiveFilters, isTrue);
    });

    test('Identifica filtro por categoria', () {
      const filter = TransactionFilter(categoryId: 'category-001');

      expect(filter.hasActiveFilters, isTrue);
    });

    test('Identifica filtro por data inicial', () {
      final filter = TransactionFilter(startDate: DateTime(2026, 12, 1));

      expect(filter.hasActiveFilters, isTrue);
    });

    test('Identifica filtro por data final', () {
      final filter = TransactionFilter(endDate: DateTime(2026, 12, 31));

      expect(filter.hasActiveFilters, isTrue);
    });

    test('Identifica filtro por pesquisa', () {
      const filter = TransactionFilter(search: 'Supermercado');

      expect(filter.hasActiveFilters, isTrue);
    });

    test('Ignora pesquisa somente com espaços', () {
      const filter = TransactionFilter(search: '   ');

      expect(filter.hasActiveFilters, isFalse);
    });

    test('Atualiza tipo usando copyWith', () {
      const filter = TransactionFilter();

      final updated = filter.copyWith(type: TransactionType.expense);

      expect(updated.type, TransactionType.expense);
      expect(filter.type, isNull);
    });

    test('Remove filtro por tipo', () {
      const filter = TransactionFilter(type: TransactionType.income);

      final updated = filter.copyWith(clearType: true);

      expect(updated.type, isNull);
    });

    test('Remove filtro por categoria', () {
      const filter = TransactionFilter(categoryId: 'category-001');

      final updated = filter.copyWith(clearCategory: true);

      expect(updated.categoryId, isNull);
    });

    test('Remove intervalo de datas', () {
      final filter = TransactionFilter(
        startDate: DateTime(2026, 12, 1),
        endDate: DateTime(2026, 12, 31),
      );

      final updated = filter.copyWith(clearStartDate: true, clearEndDate: true);

      expect(updated.startDate, isNull);
      expect(updated.endDate, isNull);
    });

    test('Preserva filtros não modificados', () {
      const filter = TransactionFilter(
        type: TransactionType.expense,
        categoryId: 'category-001',
      );

      final updated = filter.copyWith(search: 'Mercado');

      expect(updated.type, filter.type);
      expect(updated.categoryId, filter.categoryId);
      expect(updated.search, 'Mercado');
    });

    test('Filtros equivalentes possuem igualdade', () {
      const first = TransactionFilter(
        type: TransactionType.income,
        search: 'Salário',
      );

      const second = TransactionFilter(
        type: TransactionType.income,
        search: 'Salário',
      );

      expect(first, second);
      expect(first.hashCode, second.hashCode);
    });

    test('Filtros diferentes não são iguais', () {
      const first = TransactionFilter(type: TransactionType.income);

      const second = TransactionFilter(type: TransactionType.expense);

      expect(first == second, isFalse);
    });
  });
}
