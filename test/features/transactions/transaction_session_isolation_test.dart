import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:finantrack/features/auth/domain/models/auth_user.dart';
import 'package:finantrack/features/auth/presentation/providers/auth_provider.dart';
import 'package:finantrack/features/categories/domain/models/financial_category.dart';
import 'package:finantrack/features/categories/presentation/providers/category_provider.dart';
import 'package:finantrack/features/dashboard/presentation/providers/dashboard_provider.dart';
import 'package:finantrack/features/transactions/domain/models/financial_transaction.dart';
import 'package:finantrack/features/transactions/domain/models/transaction_input.dart';
import 'package:finantrack/features/transactions/domain/models/transaction_type.dart';
import 'package:finantrack/features/transactions/presentation/providers/transaction_filter_provider.dart';
import 'package:finantrack/features/transactions/presentation/providers/transaction_provider.dart';
import 'package:finantrack/features/transactions/presentation/providers/transaction_summary_provider.dart';

import 'fakes/fake_transaction_repository.dart';

final testSessionProvider = NotifierProvider<TestSessionNotifier, AuthUser?>(
  TestSessionNotifier.new,
);

class TestSessionNotifier extends Notifier<AuthUser?> {
  @override
  AuthUser? build() => null;

  void setUser(AuthUser? user) {
    state = user;
  }
}

void main() {
  late FakeTransactionRepository repository;
  late ProviderContainer container;

  const userA = AuthUser(
    id: 'test-user-001',
    email: 'usuario-a@example.com',
    fullName: 'Usuário A',
    isEmailVerified: true,
  );

  const userB = AuthUser(
    id: 'test-user-002',
    email: 'usuario-b@example.com',
    fullName: 'Usuário B',
    isEmailVerified: true,
  );

  final referenceDate = DateTime(2026, 12, 18);

  const allCategories = <FinancialCategory>[
    FinancialCategory(
      id: 'salary-a',
      userId: 'test-user-001',
      name: 'Salário A',
      type: TransactionType.income,
      icon: 'wallet',
      color: '#10B981',
    ),
    FinancialCategory(
      id: 'food-a',
      userId: 'test-user-001',
      name: 'Alimentação A',
      type: TransactionType.expense,
      icon: 'restaurant',
      color: '#3B82F6',
    ),
    FinancialCategory(
      id: 'salary-b',
      userId: 'test-user-002',
      name: 'Salário B',
      type: TransactionType.income,
      icon: 'wallet',
      color: '#10B981',
    ),
    FinancialCategory(
      id: 'transport-b',
      userId: 'test-user-002',
      name: 'Transporte B',
      type: TransactionType.expense,
      icon: 'directions_car',
      color: '#F59E0B',
    ),
  ];

  FinancialTransaction createTransaction({
    required String id,
    required String userId,
    required String categoryId,
    required String description,
    required int amountInCents,
    required TransactionType type,
  }) {
    return FinancialTransaction(
      id: id,
      userId: userId,
      categoryId: categoryId,
      description: description,
      amountInCents: amountInCents,
      type: type,
      transactionDate: referenceDate,
      createdAt: referenceDate.toUtc(),
      updatedAt: referenceDate.toUtc(),
    );
  }

  TransactionInput createInput({String description = 'Nova despesa A'}) {
    return TransactionInput(
      categoryId: 'food-a',
      description: description,
      amountInCents: 15075,
      type: TransactionType.expense,
      transactionDate: referenceDate,
    );
  }

  void changeSession(AuthUser? user) {
    repository.userId = user?.id ?? '';

    container.read(testSessionProvider.notifier).setUser(user);
  }

  Future<void> loadData() async {
    await container.read(transactionsProvider.future);
    await container.read(categoriesProvider.future);
    await container.pump();
  }

  setUp(() {
    repository = FakeTransactionRepository();

    repository.seed([
      createTransaction(
        id: 'income-a',
        userId: userA.id,
        categoryId: 'salary-a',
        description: 'Salário A',
        amountInCents: 750000,
        type: TransactionType.income,
      ),
      createTransaction(
        id: 'expense-a',
        userId: userA.id,
        categoryId: 'food-a',
        description: 'Supermercado A',
        amountInCents: 40000,
        type: TransactionType.expense,
      ),
      createTransaction(
        id: 'income-b',
        userId: userB.id,
        categoryId: 'salary-b',
        description: 'Salário B',
        amountInCents: 300000,
        type: TransactionType.income,
      ),
      createTransaction(
        id: 'expense-b',
        userId: userB.id,
        categoryId: 'transport-b',
        description: 'Combustível B',
        amountInCents: 50000,
        type: TransactionType.expense,
      ),
    ]);

    container = ProviderContainer(
      overrides: [
        currentUserProvider.overrideWith(
          (ref) => ref.watch(testSessionProvider),
        ),
        transactionRepositoryProvider.overrideWithValue(repository),
        categoriesProvider.overrideWith((ref) async {
          final user = ref.watch(currentUserProvider);

          if (user == null) {
            return <FinancialCategory>[];
          }

          // Retorna propositalmente categorias das duas contas
          // para testar a proteção do provider de dados visíveis.
          return allCategories;
        }),
        dashboardReferenceDateProvider.overrideWithValue(referenceDate),
      ],
    );

    changeSession(userA);

    container.listen(
      visibleTransactionsProvider,
      (_, _) {},
      fireImmediately: true,
    );

    container.listen(
      visibleCategoriesProvider,
      (_, _) {},
      fireImmediately: true,
    );

    container.listen(dashboardDataProvider, (_, _) {}, fireImmediately: true);

    container.listen(
      transactionControllerProvider,
      (_, _) {},
      fireImmediately: true,
    );

    container.listen(
      transactionFilterProvider,
      (_, _) {},
      fireImmediately: true,
    );
  });

  tearDown(() {
    container.dispose();
  });

  group('Isolamento de transações e categorias', () {
    test('Usuário A visualiza somente suas transações', () async {
      await loadData();

      final transactions = container
          .read(visibleTransactionsProvider)
          .requireValue;

      expect(transactions.length, 2);

      expect(
        transactions.every((transaction) => transaction.userId == userA.id),
        isTrue,
      );
    });

    test('Usuário B visualiza somente suas transações', () async {
      changeSession(userB);

      await loadData();

      final transactions = container
          .read(visibleTransactionsProvider)
          .requireValue;

      expect(transactions.length, 2);

      expect(
        transactions.every((transaction) => transaction.userId == userB.id),
        isTrue,
      );
    });

    test('Usuário desconectado não visualiza transações', () async {
      changeSession(null);

      await loadData();

      final transactions = container
          .read(visibleTransactionsProvider)
          .requireValue;

      expect(transactions, isEmpty);
    });

    test('Não exibe categorias pertencentes a outra conta', () async {
      await loadData();

      final categories = container.read(visibleCategoriesProvider).requireValue;

      expect(categories.length, 2);

      expect(
        categories.every((category) => category.userId == userA.id),
        isTrue,
      );

      expect(
        categories.any((category) => category.userId == userB.id),
        isFalse,
      );
    });

    test('Logout limpa imediatamente os dados visíveis', () async {
      await loadData();

      expect(
        container.read(visibleTransactionsProvider).requireValue,
        isNotEmpty,
      );

      changeSession(null);

      expect(container.read(visibleTransactionsProvider).requireValue, isEmpty);

      expect(container.read(visibleCategoriesProvider).requireValue, isEmpty);

      final summary = container.read(transactionSummaryProvider).requireValue;

      expect(summary.balanceInCents, 0);
      expect(summary.transactionCount, 0);

      final dashboard = container.read(dashboardDataProvider).requireValue;

      expect(dashboard.summary.balance, 0);
      expect(dashboard.recentTransactions, isEmpty);
    });

    test('Troca de conta atualiza as transações', () async {
      await loadData();

      changeSession(userB);

      await loadData();

      final transactions = container
          .read(visibleTransactionsProvider)
          .requireValue;

      expect(
        transactions.map((item) => item.id),
        unorderedEquals(['income-b', 'expense-b']),
      );
    });

    test('Troca de conta atualiza as categorias', () async {
      await loadData();

      changeSession(userB);

      await loadData();

      final categories = container.read(visibleCategoriesProvider).requireValue;

      expect(
        categories.map((item) => item.id),
        unorderedEquals(['salary-b', 'transport-b']),
      );
    });

    test('Troca de conta limpa todos os filtros', () async {
      await loadData();

      final filters = container.read(transactionFilterProvider.notifier);

      filters.setType(TransactionType.expense);
      filters.setCategory('food-a');
      filters.setSearch('Supermercado');

      filters.setDateRange(DateTime(2026, 12, 1), DateTime(2026, 12, 31));

      expect(
        container.read(transactionFilterProvider).hasActiveFilters,
        isTrue,
      );

      changeSession(userB);

      final state = container.read(transactionFilterProvider);

      expect(state.hasActiveFilters, isFalse);
      expect(state.type, isNull);
      expect(state.categoryId, isNull);
      expect(state.search, isEmpty);
      expect(state.startDate, isNull);
      expect(state.endDate, isNull);
    });
  });

  group('Isolamento do dashboard', () {
    test('Não exibe saldo antigo durante troca de conta', () async {
      await loadData();

      expect(
        container.read(dashboardDataProvider).requireValue.summary.balance,
        7100,
      );

      repository.operationDelay = const Duration(milliseconds: 50);

      changeSession(userB);

      final dashboard = container.read(dashboardDataProvider);

      expect(dashboard.isLoading, isTrue);
      expect(dashboard.hasValue, isFalse);

      await loadData();
    });

    test('Recalcula indicadores para a nova conta', () async {
      await loadData();

      changeSession(userB);

      await loadData();

      final dashboard = container.read(dashboardDataProvider).requireValue;

      expect(dashboard.summary.totalIncome, 3000);
      expect(dashboard.summary.totalExpenses, 500);
      expect(dashboard.summary.balance, 2500);

      expect(dashboard.summary.savingsRate, closeTo(83.3333, 0.001));

      expect(dashboard.recentTransactions.length, 2);
      expect(dashboard.categoryExpenses.length, 1);

      expect(dashboard.categoryExpenses.single.name, 'Transporte B');
    });
  });

  group('Isolamento de operações assíncronas', () {
    test('Consulta pendente não expõe dados antigos', () async {
      await loadData();

      final observedOwners = <String>[];

      final subscription = container.listen(visibleTransactionsProvider, (
        _,
        next,
      ) {
        if (next.isLoading || next.hasError) {
          return;
        }

        observedOwners.addAll(
          next.requireValue.map((transaction) => transaction.userId),
        );
      });

      addTearDown(subscription.close);

      repository.operationDelay = const Duration(milliseconds: 80);

      container.invalidate(transactionsProvider);

      // Inicia uma consulta da conta A.
      container.read(visibleTransactionsProvider);

      // Troca de conta antes da conclusão da consulta.
      changeSession(userB);

      container.read(visibleTransactionsProvider);

      await loadData();

      final transactions = container
          .read(visibleTransactionsProvider)
          .requireValue;

      expect(transactions.length, 2);

      expect(
        transactions.every((transaction) => transaction.userId == userB.id),
        isTrue,
      );

      expect(observedOwners, isNotEmpty);
      expect(observedOwners, everyElement(userB.id));
    });

    test('Cadastro pendente não altera estado da nova sessão', () async {
      await loadData();

      repository.operationDelay = const Duration(milliseconds: 50);

      final controller = container.read(transactionControllerProvider.notifier);

      final pending = controller.createTransaction(createInput());

      expect(container.read(transactionControllerProvider).isLoading, isTrue);

      changeSession(userB);

      final newState = container.read(transactionControllerProvider);

      expect(newState.isLoading, isFalse);
      expect(newState.hasError, isFalse);

      expect(await pending, isFalse);

      await loadData();

      final transactions = container
          .read(visibleTransactionsProvider)
          .requireValue;

      expect(transactions.length, 2);

      expect(
        transactions.every((transaction) => transaction.userId == userB.id),
        isTrue,
      );

      final state = container.read(transactionControllerProvider);

      expect(state.isLoading, isFalse);
      expect(state.hasError, isFalse);
    });

    test('Edição pendente não altera estado da nova sessão', () async {
      await loadData();

      repository.operationDelay = const Duration(milliseconds: 50);

      final controller = container.read(transactionControllerProvider.notifier);

      final pending = controller.updateTransaction(
        'expense-a',
        createInput(description: 'Despesa A atualizada'),
      );

      changeSession(userB);

      container.read(transactionControllerProvider);

      expect(await pending, isFalse);

      await loadData();

      final transactions = container
          .read(visibleTransactionsProvider)
          .requireValue;

      expect(transactions.length, 2);

      expect(
        transactions.any(
          (transaction) => transaction.description == 'Despesa A atualizada',
        ),
        isFalse,
      );

      final state = container.read(transactionControllerProvider);

      expect(state.isLoading, isFalse);
      expect(state.hasError, isFalse);
    });

    test('Exclusão pendente não altera estado da nova sessão', () async {
      await loadData();

      repository.operationDelay = const Duration(milliseconds: 50);

      final controller = container.read(transactionControllerProvider.notifier);

      final pending = controller.deleteTransaction('expense-a');

      changeSession(userB);

      container.read(transactionControllerProvider);

      expect(await pending, isFalse);

      await loadData();

      final transactions = container
          .read(visibleTransactionsProvider)
          .requireValue;

      expect(
        transactions.map((transaction) => transaction.id),
        unorderedEquals(['income-b', 'expense-b']),
      );

      final state = container.read(transactionControllerProvider);

      expect(state.isLoading, isFalse);
      expect(state.hasError, isFalse);
    });
  });
}
