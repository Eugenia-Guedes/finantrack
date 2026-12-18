import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:finantrack/features/auth/domain/models/auth_user.dart';
import 'package:finantrack/features/auth/presentation/providers/auth_provider.dart';
import 'package:finantrack/features/transactions/domain/models/financial_transaction.dart';
import 'package:finantrack/features/transactions/domain/models/transaction_input.dart';
import 'package:finantrack/features/transactions/domain/models/transaction_type.dart';
import 'package:finantrack/features/transactions/presentation/providers/transaction_filter_provider.dart';
import 'package:finantrack/features/transactions/presentation/providers/transaction_provider.dart';
import 'package:finantrack/features/transactions/presentation/providers/transaction_summary_provider.dart';

import 'fakes/fake_transaction_repository.dart';

void main() {
  late FakeTransactionRepository repository;
  late ProviderContainer container;

  const user = AuthUser(
    id: 'test-user-001',
    email: 'teste@example.com',
    fullName: 'Usuário Teste',
    isEmailVerified: true,
  );

  FinancialTransaction createTransaction({
    required String id,
    required String description,
    required int amountInCents,
    required TransactionType type,
    required String categoryId,
    String userId = 'test-user-001',
    DateTime? date,
    String? notes,
  }) {
    return FinancialTransaction(
      id: id,
      userId: userId,
      categoryId: categoryId,
      description: description,
      amountInCents: amountInCents,
      type: type,
      transactionDate: date ?? DateTime(2026, 12, 17),
      notes: notes,
      createdAt: DateTime.utc(2026, 12, 17),
      updatedAt: DateTime.utc(2026, 12, 17),
    );
  }

  setUp(() {
    repository = FakeTransactionRepository();

    repository.seed([
      createTransaction(
        id: '1',
        description: 'Salário',
        amountInCents: 750000,
        type: TransactionType.income,
        categoryId: 'salary',
      ),
      createTransaction(
        id: '2',
        description: 'Supermercado',
        amountInCents: 35000,
        type: TransactionType.expense,
        categoryId: 'food',
        notes: 'Compras da semana',
      ),
      createTransaction(
        id: '3',
        description: 'Combustível',
        amountInCents: 20000,
        type: TransactionType.expense,
        categoryId: 'transport',
        date: DateTime(2026, 12, 10),
      ),
      createTransaction(
        id: '4',
        description: 'Outro usuário',
        amountInCents: 999999,
        type: TransactionType.income,
        categoryId: 'salary',
        userId: 'other-user',
      ),
    ]);

    container = ProviderContainer(
      overrides: [
        currentUserProvider.overrideWith((ref) => user),
        transactionRepositoryProvider.overrideWithValue(repository),
      ],
    );

    container.listen(transactionsProvider, (_, _) {}, fireImmediately: true);
  });

  tearDown(() {
    container.dispose();
  });

  group('Transaction providers', () {
    test('Carrega transações do usuário', () async {
      final result = await container.read(transactionsProvider.future);

      expect(result.length, 3);
    });

    test('Não carrega registros de outro usuário', () async {
      final result = await container.read(transactionsProvider.future);

      expect(result.every((item) => item.userId == user.id), isTrue);
    });

    test('Filtra somente receitas', () async {
      await container.read(transactionsProvider.future);

      container
          .read(transactionFilterProvider.notifier)
          .setType(TransactionType.income);

      final result = container.read(filteredTransactionsProvider).requireValue;

      expect(result.length, 1);
      expect(result.first.description, 'Salário');
    });

    test('Filtra somente despesas', () async {
      await container.read(transactionsProvider.future);

      container
          .read(transactionFilterProvider.notifier)
          .setType(TransactionType.expense);

      final result = container.read(filteredTransactionsProvider).requireValue;

      expect(result.length, 2);
    });

    test('Filtra por categoria', () async {
      await container.read(transactionsProvider.future);

      container.read(transactionFilterProvider.notifier).setCategory('food');

      final result = container.read(filteredTransactionsProvider).requireValue;

      expect(result.length, 1);
      expect(result.first.description, 'Supermercado');
    });

    test('Pesquisa por descrição', () async {
      await container.read(transactionsProvider.future);

      container
          .read(transactionFilterProvider.notifier)
          .setSearch('SUPERMERCADO');

      final result = container.read(filteredTransactionsProvider).requireValue;

      expect(result.length, 1);
    });

    test('Pesquisa por observações', () async {
      await container.read(transactionsProvider.future);

      container
          .read(transactionFilterProvider.notifier)
          .setSearch('compras da semana');

      final result = container.read(filteredTransactionsProvider).requireValue;

      expect(result.length, 1);
      expect(result.first.description, 'Supermercado');
    });

    test('Retorna lista vazia quando não encontra resultados', () async {
      await container.read(transactionsProvider.future);

      container
          .read(transactionFilterProvider.notifier)
          .setSearch('inexistente');

      final result = container.read(filteredTransactionsProvider).requireValue;

      expect(result, isEmpty);
    });

    test('Filtra por intervalo de datas', () async {
      await container.read(transactionsProvider.future);

      container
          .read(transactionFilterProvider.notifier)
          .setDateRange(DateTime(2026, 12, 15), DateTime(2026, 12, 31));

      final result = container.read(filteredTransactionsProvider).requireValue;

      expect(result.length, 2);
    });

    test('Limpa todos os filtros', () async {
      await container.read(transactionsProvider.future);

      final notifier = container.read(transactionFilterProvider.notifier);

      notifier.setType(TransactionType.income);
      notifier.setSearch('Salário');
      notifier.clearFilters();

      final result = container.read(filteredTransactionsProvider).requireValue;

      expect(result.length, 3);
    });

    test('Calcula resumo financeiro completo', () async {
      await container.read(transactionsProvider.future);

      final summary = container.read(transactionSummaryProvider).requireValue;

      expect(summary.incomeInCents, 750000);
      expect(summary.expensesInCents, 55000);
      expect(summary.balanceInCents, 695000);
      expect(summary.transactionCount, 3);
    });

    test('Calcula resumo das transações filtradas', () async {
      await container.read(transactionsProvider.future);

      container
          .read(transactionFilterProvider.notifier)
          .setType(TransactionType.expense);

      final summary = container
          .read(filteredTransactionSummaryProvider)
          .requireValue;

      expect(summary.incomeInCents, 0);
      expect(summary.expensesInCents, 55000);
      expect(summary.transactionCount, 2);
    });

    test('Carrega mais de uma página de registros', () async {
      repository.seed(
        List.generate(
          205,
          (index) => createTransaction(
            id: 'transaction-$index',
            description: 'Transação $index',
            amountInCents: 100,
            type: TransactionType.expense,
            categoryId: 'food',
          ),
        ),
      );

      container.invalidate(transactionsProvider);

      final result = await container.read(transactionsProvider.future);

      expect(result.length, 205);
      expect(repository.getCalls, greaterThanOrEqualTo(3));
    });

    test('Atualiza listagem após cadastro', () async {
      await container.read(transactionsProvider.future);

      final controller = container.read(transactionControllerProvider.notifier);

      final success = await controller.createTransaction(
        TransactionInput(
          categoryId: 'food',
          description: 'Restaurante',
          amountInCents: 15000,
          type: TransactionType.expense,
          transactionDate: DateTime(2026, 12, 17),
        ),
      );

      expect(success, isTrue);

      final result = await container.read(transactionsProvider.future);

      expect(result.length, 4);
    });

    test('Retorna lista vazia sem usuário autenticado', () async {
      final anonymousContainer = ProviderContainer(
        overrides: [
          currentUserProvider.overrideWith((ref) => null),
          transactionRepositoryProvider.overrideWithValue(repository),
        ],
      );

      addTearDown(anonymousContainer.dispose);

      anonymousContainer.listen(
        transactionsProvider,
        (_, _) {},
        fireImmediately: true,
      );

      final result = await anonymousContainer.read(transactionsProvider.future);

      expect(result, isEmpty);
    });
  });
}
