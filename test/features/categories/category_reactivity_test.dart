import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:finantrack/features/auth/presentation/providers/auth_provider.dart';
import 'package:finantrack/features/categories/domain/models/category_input.dart';
import 'package:finantrack/features/categories/domain/models/financial_category.dart';
import 'package:finantrack/features/categories/presentation/providers/category_controller.dart';
import 'package:finantrack/features/categories/presentation/providers/category_provider.dart';
import 'package:finantrack/features/transactions/domain/models/transaction_type.dart';

import 'package:finantrack/features/dashboard/presentation/providers/dashboard_provider.dart';
import 'package:finantrack/features/transactions/domain/models/financial_transaction.dart';
import 'package:finantrack/features/transactions/presentation/providers/transaction_provider.dart';

import '../auth/fakes/fake_auth_repository.dart';
import 'fakes/fake_category_repository.dart';

void main() {
  late ProviderContainer container;
  late FakeAuthRepository authRepository;
  late FakeCategoryRepository repository;
  late CategoryController controller;

  final referenceDate = DateTime(2026, 12, 18);

  final dashboardTransactions = [
    FinancialTransaction(
      id: 'dashboard-expense-001',
      userId: 'test-user-001',
      categoryId: 'expense-001',
      description: 'Mensalidade da academia',
      amountInCents: 15000,
      type: TransactionType.expense,
      transactionDate: referenceDate,
      createdAt: referenceDate.toUtc(),
      updatedAt: referenceDate.toUtc(),
    ),
    FinancialTransaction(
      id: 'dashboard-income-001',
      userId: 'test-user-001',
      categoryId: 'income-001',
      description: 'Pagamento mensal',
      amountInCents: 750000,
      type: TransactionType.income,
      transactionDate: referenceDate,
      createdAt: referenceDate.toUtc(),
      updatedAt: referenceDate.toUtc(),
    ),
  ];

  const expense = FinancialCategory(
    id: 'expense-001',
    userId: 'test-user-001',
    name: 'Academia',
    type: TransactionType.expense,
    icon: 'fitness_center',
    color: '#059669',
  );

  const income = FinancialCategory(
    id: 'income-001',
    userId: 'test-user-001',
    name: 'Salário',
    type: TransactionType.income,
    icon: 'wallet',
    color: '#10B981',
    isDefault: true,
  );

  const foreignCategory = FinancialCategory(
    id: 'foreign-001',
    userId: 'test-user-002',
    name: 'Categoria privada',
    type: TransactionType.expense,
    icon: 'category',
    color: '#EF4444',
  );

  const newExpense = CategoryInput(
    name: 'Viagens',
    type: TransactionType.expense,
    icon: 'flight',
    color: '#14B8A6',
  );

  const newIncome = CategoryInput(
    name: 'Consultoria',
    type: TransactionType.income,
    icon: 'work',
    color: '#10B981',
  );

  List<FinancialCategory> visibleByType(TransactionType type) {
    return container.read(categoriesByTypeProvider(type)).requireValue;
  }

  Future<void> refreshCompleted() async {
    await container.read(categoriesProvider.future);
    await container.pump();
  }

  setUp(() async {
    authRepository = FakeAuthRepository();

    repository = FakeCategoryRepository();

    repository.seed([expense, income, foreignCategory]);

    await authRepository.signIn(
      email: 'teste@example.com',
      password: 'Password123!',
    );

    container = ProviderContainer(
      overrides: [
        authRepositoryProvider.overrideWithValue(authRepository),
        categoryRepositoryProvider.overrideWithValue(repository),
        dashboardReferenceDateProvider.overrideWithValue(referenceDate),
        transactionsProvider.overrideWith((ref) async {
          final userId = ref.watch(
            currentUserProvider.select((user) => user?.id),
          );

          return dashboardTransactions
              .where((transaction) => transaction.userId == userId)
              .toList();
        }),
      ],
    );

    container.listen(authStateProvider, (_, _) {}, fireImmediately: true);

    await container.read(authStateProvider.future);

    container.listen(
      visibleCategoriesProvider,
      (_, _) {},
      fireImmediately: true,
    );

    for (final type in TransactionType.values) {
      container.listen(
        categoriesByTypeProvider(type),
        (_, _) {},
        fireImmediately: true,
      );
    }

    await refreshCompleted();

    container.listen(dashboardDataProvider, (_, _) {}, fireImmediately: true);

    await container.read(transactionsProvider.future);
    await container.pump();

    controller = container.read(categoryControllerProvider.notifier);
  });

  tearDown(() async {
    container.dispose();
    await authRepository.dispose();
  });

  group('Category provider reactivity', () {
    test('exposes only expense categories', () {
      expect(visibleByType(TransactionType.expense), [expense]);
    });

    test('exposes only income categories', () {
      expect(visibleByType(TransactionType.income), [income]);
    });

    test('does not expose foreign categories', () {
      final categories = container.read(visibleCategoriesProvider).requireValue;

      expect(categories, hasLength(2));
      expect(categories, isNot(contains(foreignCategory)));
    });

    test('updates expense provider after creation', () async {
      expect(await controller.createCategory(newExpense), isTrue);

      await refreshCompleted();

      final categories = visibleByType(TransactionType.expense);

      expect(categories, hasLength(2));

      expect(categories.map((category) => category.name), contains('Viagens'));
    });

    test('updates income provider after creation', () async {
      expect(await controller.createCategory(newIncome), isTrue);

      await refreshCompleted();

      expect(visibleByType(TransactionType.income), hasLength(2));
    });

    test('expense creation does not alter income list', () async {
      await controller.createCategory(newExpense);

      await refreshCompleted();

      expect(visibleByType(TransactionType.income), [income]);
    });

    test('reflects edited name icon and color', () async {
      await controller.updateCategory(expense.id, newExpense);

      await refreshCompleted();

      final updated = visibleByType(TransactionType.expense).single;

      expect(updated.id, expense.id);
      expect(updated.name, 'Viagens');
      expect(updated.icon, 'flight');
      expect(updated.color, '#14B8A6');
    });

    test('removes deleted category from filtered provider', () async {
      await controller.deleteCategory(expense.id);

      await refreshCompleted();

      expect(visibleByType(TransactionType.expense), isEmpty);

      expect(visibleByType(TransactionType.income), [income]);
    });

    test('preserves list after failed deletion', () async {
      expect(await controller.deleteCategory(income.id), isFalse);

      expect(visibleByType(TransactionType.income), [income]);
    });

    test('clears both category types after logout', () async {
      await authRepository.signOut();

      await container.pump();

      repository.userId = null;

      await refreshCompleted();

      expect(visibleByType(TransactionType.expense), isEmpty);

      expect(visibleByType(TransactionType.income), isEmpty);
    });
  });

  group('Dashboard category reactivity', () {
    test('Exibe identidade visual inicial das categorias', () {
      final data = container.read(dashboardDataProvider).requireValue;

      final transaction = data.recentTransactions.firstWhere(
        (transaction) => transaction.id == 'dashboard-expense-001',
      );

      expect(transaction.category, 'Academia');
      expect(transaction.categoryIcon, 'fitness_center');
      expect(transaction.categoryColor, '#059669');
    });

    test('Atualiza nome ícone e cor após edição da categoria', () async {
      expect(await controller.updateCategory(expense.id, newExpense), isTrue);

      await refreshCompleted();

      final data = container.read(dashboardDataProvider).requireValue;

      final transaction = data.recentTransactions.firstWhere(
        (transaction) => transaction.id == 'dashboard-expense-001',
      );

      expect(transaction.category, 'Viagens');
      expect(transaction.categoryIcon, 'flight');
      expect(transaction.categoryColor, '#14B8A6');
    });

    test('Atualiza nome e cor no gráfico de despesas', () async {
      expect(await controller.updateCategory(expense.id, newExpense), isTrue);

      await refreshCompleted();

      final data = container.read(dashboardDataProvider).requireValue;

      final category = data.categoryExpenses.single;

      expect(category.name, 'Viagens');
      expect(category.colorValue, 0xFF14B8A6);
      expect(category.amount, 150);
    });

    test('Preserva resumo financeiro após personalização', () async {
      final before = container.read(dashboardDataProvider).requireValue;

      expect(await controller.updateCategory(expense.id, newExpense), isTrue);

      await refreshCompleted();

      final after = container.read(dashboardDataProvider).requireValue;

      expect(after.summary.totalIncome, 7500);
      expect(after.summary.totalExpenses, 150);
      expect(after.summary.balance, 7350);

      expect(after.summary.balance, before.summary.balance);
      expect(after.summary.savingsRate, before.summary.savingsRate);
      expect(after.recentTransactions.length, 2);
    });

    test('Edição de despesa não modifica identidade da receita', () async {
      expect(await controller.updateCategory(expense.id, newExpense), isTrue);

      await refreshCompleted();

      final data = container.read(dashboardDataProvider).requireValue;

      final transaction = data.recentTransactions.firstWhere(
        (transaction) => transaction.id == 'dashboard-income-001',
      );

      expect(transaction.category, 'Salário');
      expect(transaction.categoryIcon, 'wallet');
      expect(transaction.categoryColor, '#10B981');
      expect(transaction.amount, 7500);
    });

    test('Atualiza identidade de uma categoria padrão de receita', () async {
      expect(await controller.updateCategory(income.id, newIncome), isTrue);

      await refreshCompleted();

      final data = container.read(dashboardDataProvider).requireValue;

      final transaction = data.recentTransactions.firstWhere(
        (transaction) => transaction.id == 'dashboard-income-001',
      );

      expect(transaction.category, 'Consultoria');
      expect(transaction.categoryIcon, 'work');
      expect(transaction.categoryColor, '#10B981');
      expect(transaction.amount, 7500);
    });

    test(
      'Preserva dashboard após tentativa de excluir categoria vinculada',
      () async {
        repository.markCategoryAsLinked(expense.id);

        expect(await controller.deleteCategory(expense.id), isFalse);

        await refreshCompleted();

        final data = container.read(dashboardDataProvider).requireValue;

        expect(data.summary.balance, 7350);
        expect(data.categoryExpenses.single.name, 'Academia');
        expect(data.recentTransactions.length, 2);
      },
    );

    test('Limpa dados financeiros do dashboard após logout', () async {
      await authRepository.signOut();

      await container.pump();

      repository.userId = null;

      await refreshCompleted();
      await container.read(transactionsProvider.future);
      await container.pump();

      final data = container.read(dashboardDataProvider).requireValue;

      expect(data.recentTransactions, isEmpty);
      expect(data.categoryExpenses, isEmpty);
      expect(data.summary.totalIncome, 0);
      expect(data.summary.totalExpenses, 0);
      expect(data.summary.balance, 0);
    });
  });
}
