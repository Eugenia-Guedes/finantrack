import 'package:flutter_test/flutter_test.dart';

import 'package:finantrack/features/transactions/domain/models/transaction_filter.dart';
import 'package:finantrack/features/transactions/domain/models/transaction_type.dart';

import 'package:finantrack/features/transactions/domain/models/transaction_period.dart';
import 'package:finantrack/features/transactions/domain/models/transaction_sort_order.dart';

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


  group('TransactionFilter - Advanced', () {
    test('Possui configurações iniciais corretas', () {
      const filter = TransactionFilter();

      expect(filter.period, TransactionPeriod.all);
      expect(filter.sortOrder, TransactionSortOrder.newest);
      expect(filter.minAmountInCents, isNull);
      expect(filter.maxAmountInCents, isNull);
      expect(filter.activeFilterCount, 0);
      expect(filter.hasCustomConfiguration, isFalse);
    });

    test('Identifica valor mínimo ativo', () {
      const filter = TransactionFilter(
        minAmountInCents: 10000,
      );

      expect(filter.hasAmountFilter, isTrue);
      expect(filter.hasActiveFilters, isTrue);
      expect(filter.activeFilterCount, 1);
    });

    test('Identifica valor máximo ativo', () {
      const filter = TransactionFilter(
        maxAmountInCents: 50000,
      );

      expect(filter.hasAmountFilter, isTrue);
      expect(filter.activeFilterCount, 1);
    });

    test('Conta intervalo monetário como um único filtro', () {
      const filter = TransactionFilter(
        minAmountInCents: 10000,
        maxAmountInCents: 50000,
      );

      expect(filter.activeFilterCount, 1);
    });

    test('Reconhece valor zero como limite ativo', () {
      const filter = TransactionFilter(
        minAmountInCents: 0,
      );

      expect(filter.hasAmountFilter, isTrue);
      expect(filter.activeFilterCount, 1);
    });

    test('Conta intervalo de datas como um único filtro', () {
      final filter = TransactionFilter(
        startDate: DateTime(2026, 12, 1),
        endDate: DateTime(2026, 12, 31),
      );

      expect(filter.hasDateFilter, isTrue);
      expect(filter.activeFilterCount, 1);
    });

    test('Contabiliza todos os cinco grupos de filtros', () {
      final filter = TransactionFilter(
        type: TransactionType.expense,
        categoryId: 'food',
        search: 'Mercado',
        startDate: DateTime(2026, 12, 1),
        endDate: DateTime(2026, 12, 31),
        minAmountInCents: 10000,
        maxAmountInCents: 50000,
      );

      expect(filter.activeFilterCount, 5);
    });

    test('Ordenação não aumenta quantidade de filtros ativos', () {
      const filter = TransactionFilter(
        sortOrder: TransactionSortOrder.highestAmount,
      );

      expect(filter.hasCustomSort, isTrue);
      expect(filter.hasActiveFilters, isFalse);
      expect(filter.activeFilterCount, 0);
      expect(filter.hasCustomConfiguration, isTrue);
    });

    test('Atualiza limites monetários usando copyWith', () {
      const original = TransactionFilter();

      final updated = original.copyWith(
        minAmountInCents: 10000,
        maxAmountInCents: 50000,
      );

      expect(updated.minAmountInCents, 10000);
      expect(updated.maxAmountInCents, 50000);
      expect(original.hasAmountFilter, isFalse);
    });

    test('Remove somente o valor mínimo', () {
      const filter = TransactionFilter(
        minAmountInCents: 10000,
        maxAmountInCents: 50000,
      );

      final updated = filter.copyWith(clearMinAmount: true);

      expect(updated.minAmountInCents, isNull);
      expect(updated.maxAmountInCents, 50000);
    });

    test('Remove somente o valor máximo', () {
      const filter = TransactionFilter(
        minAmountInCents: 10000,
        maxAmountInCents: 50000,
      );

      final updated = filter.copyWith(clearMaxAmount: true);

      expect(updated.minAmountInCents, 10000);
      expect(updated.maxAmountInCents, isNull);
    });

    test('Remove ambos os limites monetários', () {
      const filter = TransactionFilter(
        minAmountInCents: 10000,
        maxAmountInCents: 50000,
      );

      final updated = filter.copyWith(
        clearMinAmount: true,
        clearMaxAmount: true,
      );

      expect(updated.hasAmountFilter, isFalse);
      expect(updated.hasActiveFilters, isFalse);
    });

    test('Atualiza período e ordenação preservando demais filtros', () {
      const filter = TransactionFilter(
        type: TransactionType.expense,
        search: 'Academia',
        minAmountInCents: 10000,
      );

      final updated = filter.copyWith(
        period: TransactionPeriod.currentMonth,
        sortOrder: TransactionSortOrder.lowestAmount,
      );

      expect(updated.period, TransactionPeriod.currentMonth);
      expect(updated.sortOrder, TransactionSortOrder.lowestAmount);
      expect(updated.type, TransactionType.expense);
      expect(updated.search, 'Academia');
      expect(updated.minAmountInCents, 10000);
    });

    test('Considera novos atributos na igualdade e hashCode', () {
      const first = TransactionFilter(
        minAmountInCents: 10000,
        maxAmountInCents: 50000,
        period: TransactionPeriod.custom,
        sortOrder: TransactionSortOrder.highestAmount,
      );

      const second = TransactionFilter(
        minAmountInCents: 10000,
        maxAmountInCents: 50000,
        period: TransactionPeriod.custom,
        sortOrder: TransactionSortOrder.highestAmount,
      );

      expect(first, second);
      expect(first.hashCode, second.hashCode);
    });

    test('Detecta diferenças em cada novo atributo', () {
      const original = TransactionFilter();

      expect(
        original.copyWith(minAmountInCents: 100),
        isNot(original),
      );

      expect(
        original.copyWith(maxAmountInCents: 500),
        isNot(original),
      );

      expect(
        original.copyWith(period: TransactionPeriod.today),
        isNot(original),
      );

      expect(
        original.copyWith(sortOrder: TransactionSortOrder.oldest),
        isNot(original),
      );
    });
  });

}