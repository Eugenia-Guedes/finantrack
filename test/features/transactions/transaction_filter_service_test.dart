import 'package:flutter_test/flutter_test.dart';

import 'package:finantrack/features/transactions/domain/models/financial_transaction.dart';
import 'package:finantrack/features/transactions/domain/models/transaction_filter.dart';
import 'package:finantrack/features/transactions/domain/models/transaction_sort_order.dart';
import 'package:finantrack/features/transactions/domain/models/transaction_type.dart';
import 'package:finantrack/features/transactions/domain/services/transaction_filter_service.dart';

FinancialTransaction makeTransaction({
  required String id,
  required String description,
  required String categoryId,
  required int amountInCents,
  required TransactionType type,
  required DateTime date,
  DateTime? createdAt,
  String? notes,
}) {
  return FinancialTransaction(
    id: id,
    userId: 'test-user-001',
    categoryId: categoryId,
    description: description,
    amountInCents: amountInCents,
    type: type,
    transactionDate: date,
    notes: notes,
    createdAt: createdAt ?? date,
    updatedAt: createdAt ?? date,
  );
}

void main() {
  late List<FinancialTransaction> transactions;

  const categoryNames = {
    'salary': 'Salário',
    'food': 'Alimentação',
    'transport': 'Transporte',
    'fitness': 'Academia',
    'freelance': 'Freelance',
  };

  setUp(() {
    transactions = [
      makeTransaction(
        id: 't1',
        description: 'Pagamento mensal',
        categoryId: 'salary',
        amountInCents: 750000,
        type: TransactionType.income,
        date: DateTime(2026, 12, 1),
      ),
      makeTransaction(
        id: 't2',
        description: 'Supermercado',
        categoryId: 'food',
        amountInCents: 25000,
        type: TransactionType.expense,
        date: DateTime(2026, 12, 5),
        notes: 'Compras da semana',
      ),
      makeTransaction(
        id: 't3',
        description: 'Combustível',
        categoryId: 'transport',
        amountInCents: 15000,
        type: TransactionType.expense,
        date: DateTime(2026, 12, 10),
      ),
      makeTransaction(
        id: 't4',
        description: 'Mensalidade',
        categoryId: 'fitness',
        amountInCents: 10000,
        type: TransactionType.expense,
        date: DateTime(2026, 12, 15),
      ),
      makeTransaction(
        id: 't5',
        description: 'Projeto de software',
        categoryId: 'freelance',
        amountInCents: 120000,
        type: TransactionType.income,
        date: DateTime(2026, 12, 20),
        notes: 'Desenvolvimento Flutter',
      ),
      makeTransaction(
        id: 't6',
        description: 'Restaurante',
        categoryId: 'food',
        amountInCents: 8000,
        type: TransactionType.expense,
        date: DateTime(2026, 11, 30),
      ),
    ];
  });

  List<FinancialTransaction> apply(TransactionFilter filter) {
    return TransactionFilterService.apply(
      transactions: transactions,
      filter: filter,
      categoryNames: categoryNames,
    );
  }

  List<String> ids(TransactionFilter filter) {
    return apply(filter).map((item) => item.id).toList();
  }

  group('TransactionFilterService - Filtros básicos', () {
    test('Retorna lista vazia quando não existem transações', () {
      final result = TransactionFilterService.apply(
        transactions: [],
        filter: const TransactionFilter(),
      );

      expect(result, isEmpty);
    });

    test('Retorna todas as transações sem filtros ativos', () {
      expect(apply(const TransactionFilter()), hasLength(6));
    });

    test('Filtra somente receitas', () {
      expect(ids(const TransactionFilter(type: TransactionType.income)), [
        't5',
        't1',
      ]);
    });

    test('Filtra somente despesas', () {
      expect(ids(const TransactionFilter(type: TransactionType.expense)), [
        't4',
        't3',
        't2',
        't6',
      ]);
    });

    test('Filtra por categoria específica', () {
      expect(ids(const TransactionFilter(categoryId: 'food')), ['t2', 't6']);
    });

    test('Retorna vazio para categoria inexistente', () {
      expect(apply(const TransactionFilter(categoryId: 'unknown')), isEmpty);
    });
  });

  group('TransactionFilterService - Datas', () {
    test('Filtra pela data inicial inclusiva', () {
      expect(ids(TransactionFilter(startDate: DateTime(2026, 12, 10))), [
        't5',
        't4',
        't3',
      ]);
    });

    test('Filtra pela data final inclusiva', () {
      expect(ids(TransactionFilter(endDate: DateTime(2026, 12, 5))), [
        't2',
        't1',
        't6',
      ]);
    });

    test('Filtra intervalo completo de datas', () {
      expect(
        ids(
          TransactionFilter(
            startDate: DateTime(2026, 12, 5),
            endDate: DateTime(2026, 12, 15),
          ),
        ),
        ['t4', 't3', 't2'],
      );
    });

    test('Filtra transações de um único dia', () {
      expect(
        ids(
          TransactionFilter(
            startDate: DateTime(2026, 12, 10),
            endDate: DateTime(2026, 12, 10),
          ),
        ),
        ['t3'],
      );
    });

    test('Ignora horários na comparação das datas', () {
      expect(
        ids(
          TransactionFilter(
            startDate: DateTime(2026, 12, 10, 23, 59),
            endDate: DateTime(2026, 12, 10, 23, 59),
          ),
        ),
        ['t3'],
      );
    });
  });

  group('TransactionFilterService - Pesquisa', () {
    test('Pesquisa pela descrição', () {
      expect(ids(const TransactionFilter(search: 'Supermercado')), ['t2']);
    });

    test('Pesquisa sem diferenciar maiúsculas e minúsculas', () {
      expect(ids(const TransactionFilter(search: 'SUPERMERCADO')), ['t2']);
    });

    test('Remove espaços externos da pesquisa', () {
      expect(ids(const TransactionFilter(search: '  Supermercado  ')), ['t2']);
    });

    test('Pesquisa pelo conteúdo das observações', () {
      expect(ids(const TransactionFilter(search: 'Flutter')), ['t5']);
    });

    test('Pesquisa pelo nome da categoria', () {
      expect(ids(const TransactionFilter(search: 'Alimentação')), ['t2', 't6']);
    });

    test('Pesquisa categoria sem diferenciar caixa', () {
      expect(ids(const TransactionFilter(search: 'ACADEMIA')), ['t4']);
    });

    test('Retorna vazio quando pesquisa não encontra resultados', () {
      expect(apply(const TransactionFilter(search: 'Inexistente')), isEmpty);
    });
  });

  group('TransactionFilterService - Valores monetários', () {
    test('Aplica valor mínimo inclusivo', () {
      expect(ids(const TransactionFilter(minAmountInCents: 25000)), [
        't5',
        't2',
        't1',
      ]);
    });

    test('Aplica valor máximo inclusivo', () {
      expect(ids(const TransactionFilter(maxAmountInCents: 15000)), [
        't4',
        't3',
        't6',
      ]);
    });

    test('Aplica intervalo monetário completo', () {
      expect(
        ids(
          const TransactionFilter(
            minAmountInCents: 10000,
            maxAmountInCents: 25000,
          ),
        ),
        ['t4', 't3', 't2'],
      );
    });

    test('Permite buscar valor monetário exato', () {
      expect(
        ids(
          const TransactionFilter(
            minAmountInCents: 15000,
            maxAmountInCents: 15000,
          ),
        ),
        ['t3'],
      );
    });

    test('Valor mínimo zero não exclui transações positivas', () {
      expect(apply(const TransactionFilter(minAmountInCents: 0)), hasLength(6));
    });
  });

  group('TransactionFilterService - Ordenação', () {
    test('Ordena pelas transações mais recentes', () {
      expect(
        ids(const TransactionFilter(sortOrder: TransactionSortOrder.newest)),
        ['t5', 't4', 't3', 't2', 't1', 't6'],
      );
    });

    test('Ordena pelas transações mais antigas', () {
      expect(
        ids(const TransactionFilter(sortOrder: TransactionSortOrder.oldest)),
        ['t6', 't1', 't2', 't3', 't4', 't5'],
      );
    });

    test('Ordena do maior para o menor valor absoluto', () {
      expect(
        ids(
          const TransactionFilter(
            sortOrder: TransactionSortOrder.highestAmount,
          ),
        ),
        ['t1', 't5', 't2', 't3', 't4', 't6'],
      );
    });

    test('Ordena do menor para o maior valor absoluto', () {
      expect(
        ids(
          const TransactionFilter(sortOrder: TransactionSortOrder.lowestAmount),
        ),
        ['t6', 't4', 't3', 't2', 't5', 't1'],
      );
    });

    test('Desempata valores iguais por data mais recente', () {
      transactions.add(
        makeTransaction(
          id: 't7',
          description: 'Nova mensalidade',
          categoryId: 'fitness',
          amountInCents: 10000,
          type: TransactionType.expense,
          date: DateTime(2026, 12, 22),
        ),
      );

      expect(
        ids(
          const TransactionFilter(
            minAmountInCents: 10000,
            maxAmountInCents: 10000,
            sortOrder: TransactionSortOrder.highestAmount,
          ),
        ),
        ['t7', 't4'],
      );
    });
  });

  group('TransactionFilterService - Combinação e integridade', () {
    test('Combina tipo, categoria, datas, pesquisa e valores', () {
      final filter = TransactionFilter(
        type: TransactionType.expense,
        categoryId: 'food',
        search: 'Alimentação',
        startDate: DateTime(2026, 12, 1),
        endDate: DateTime(2026, 12, 31),
        minAmountInCents: 10000,
        maxAmountInCents: 30000,
        sortOrder: TransactionSortOrder.highestAmount,
      );

      expect(ids(filter), ['t2']);
    });

    test('Preserva lista original e retorna lista imutável', () {
      final original = List<FinancialTransaction>.of(transactions);

      final result = apply(
        const TransactionFilter(sortOrder: TransactionSortOrder.highestAmount),
      );

      expect(transactions, orderedEquals(original));

      expect(() => result.clear(), throwsUnsupportedError);
    });
  });
}
