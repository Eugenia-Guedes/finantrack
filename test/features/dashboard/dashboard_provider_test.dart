import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:finantrack/features/categories/domain/models/financial_category.dart';
import 'package:finantrack/features/categories/presentation/providers/category_provider.dart';
import 'package:finantrack/features/dashboard/presentation/providers/dashboard_provider.dart';
import 'package:finantrack/features/transactions/domain/models/financial_transaction.dart';
import 'package:finantrack/features/transactions/domain/models/transaction_type.dart';
import 'package:finantrack/features/transactions/presentation/providers/transaction_provider.dart';

void main() {
  const userId = 'test-user-001';

  final referenceDate = DateTime(2026, 12, 18);

  const categories = <FinancialCategory>[
    FinancialCategory(
      id: 'salary',
      userId: userId,
      name: 'Salário',
      type: TransactionType.income,
      icon: 'wallet',
      color: '#10B981',
    ),
    FinancialCategory(
      id: 'housing',
      userId: userId,
      name: 'Moradia',
      type: TransactionType.expense,
      icon: 'home',
      color: '#059669',
    ),
    FinancialCategory(
      id: 'food',
      userId: userId,
      name: 'Alimentação',
      type: TransactionType.expense,
      icon: 'restaurant',
      color: '#3B82F6',
    ),
    FinancialCategory(
      id: 'transport',
      userId: userId,
      name: 'Transporte',
      type: TransactionType.expense,
      icon: 'directions_car',
      color: '#F59E0B',
    ),
    FinancialCategory(
      id: 'others',
      userId: userId,
      name: 'Outros',
      type: TransactionType.expense,
      icon: 'category',
      color: '#94A3B8',
    ),
  ];

  FinancialTransaction createTransaction({
    required String id,
    required String categoryId,
    required String description,
    required int amountInCents,
    required TransactionType type,
    required DateTime date,
  }) {
    return FinancialTransaction(
      id: id,
      userId: userId,
      categoryId: categoryId,
      description: description,
      amountInCents: amountInCents,
      type: type,
      transactionDate: date,
      createdAt: date.toUtc(),
      updatedAt: date.toUtc(),
    );
  }

  final transactions = <FinancialTransaction>[
    createTransaction(
      id: 'transaction-001',
      categoryId: 'salary',
      description: 'Salário',
      amountInCents: 750000,
      type: TransactionType.income,
      date: DateTime(2026, 12, 18),
    ),
    createTransaction(
      id: 'transaction-002',
      categoryId: 'housing',
      description: 'Aluguel',
      amountInCents: 106000,
      type: TransactionType.expense,
      date: DateTime(2026, 12, 17),
    ),
    createTransaction(
      id: 'transaction-003',
      categoryId: 'food',
      description: 'Supermercado',
      amountInCents: 66250,
      type: TransactionType.expense,
      date: DateTime(2026, 12, 16),
    ),
    createTransaction(
      id: 'transaction-004',
      categoryId: 'transport',
      description: 'Combustível',
      amountInCents: 53000,
      type: TransactionType.expense,
      date: DateTime(2026, 12, 15),
    ),
    createTransaction(
      id: 'transaction-005',
      categoryId: 'others',
      description: 'Outras despesas',
      amountInCents: 39750,
      type: TransactionType.expense,
      date: DateTime(2026, 12, 14),
    ),
  ];

  ProviderContainer createContainer({
    AsyncValue<List<FinancialTransaction>>? transactionState,
    AsyncValue<List<FinancialCategory>>? categoryState,
    DateTime? date,
  }) {
    return ProviderContainer(
      overrides: [
        visibleTransactionsProvider.overrideWith(
          (ref) => transactionState ?? AsyncData(transactions),
        ),
        visibleCategoriesProvider.overrideWith(
          (ref) => categoryState ?? const AsyncData(categories),
        ),
        dashboardReferenceDateProvider.overrideWithValue(date ?? referenceDate),
      ],
    );
  }

  late ProviderContainer container;

  setUp(() {
    container = createContainer();
  });

  tearDown(() {
    container.dispose();
  });

  group('Dashboard Providers', () {
    test('Retorna o resumo financeiro corretamente', () {
      final summary = container.read(financialSummaryProvider);

      expect(summary.totalIncome, 7500);
      expect(summary.totalExpenses, 2650);
      expect(summary.balance, 4850);
    });

    test('Retorna seis meses de evolução financeira', () {
      final balances = container.read(monthlyBalancesProvider);

      expect(balances.length, 6);
      expect(balances.first.month, 'Jul');
      expect(balances.last.month, 'Dez');
      expect(balances.last.income, 7500);
      expect(balances.last.expenses, 2650);
    });

    test('Retorna quatro categorias de despesas', () {
      final expenses = container.read(categoryExpensesProvider);

      expect(expenses.length, 4);
    });

    test('Total das categorias corresponde às despesas', () {
      final expenses = container.read(categoryExpensesProvider);

      final summary = container.read(financialSummaryProvider);

      final total = expenses.fold<double>(
        0,
        (sum, category) => sum + category.amount,
      );

      expect(total, closeTo(summary.totalExpenses, 0.001));
    });

    test('Retorna cinco transações recentes', () {
      final recent = container.read(recentTransactionsProvider);

      expect(recent.length, 5);
      expect(recent.first.description, 'Salário');
    });

    test('Transações estão ordenadas da mais recente para a mais antiga', () {
      final recent = container.read(recentTransactionsProvider);

      for (var i = 0; i < recent.length - 1; i++) {
        expect(recent[i].date.isBefore(recent[i + 1].date), isFalse);
      }
    });

    test('Retorna dashboard consolidado com sucesso', () {
      final dashboard = container.read(dashboardDataProvider);

      expect(dashboard.hasValue, isTrue);
      expect(dashboard.isLoading, isFalse);
      expect(dashboard.hasError, isFalse);

      final data = dashboard.requireValue;

      expect(data.summary.balance, 4850);
      expect(data.monthlyBalances.length, 6);
      expect(data.categoryExpenses.length, 4);
      expect(data.recentTransactions.length, 5);
    });

    test('Calcula corretamente a taxa de economia mensal', () {
      final summary = container.read(financialSummaryProvider);

      expect(summary.savingsRate, closeTo(64.6667, 0.001));
    });

    test('Retorna categorias ordenadas pelo maior valor', () {
      final expenses = container.read(categoryExpensesProvider);

      expect(expenses.map((category) => category.name).toList(), [
        'Moradia',
        'Alimentação',
        'Transporte',
        'Outros',
      ]);

      expect(expenses.first.amount, 1060);
      expect(expenses.last.amount, 397.50);
    });

    test('Retorna zero para meses sem movimentações', () {
      final balances = container.read(monthlyBalancesProvider);

      for (final month in balances.take(5)) {
        expect(month.income, 0);
        expect(month.expenses, 0);
        expect(month.balance, 0);
      }
    });

    test('Separa saldo acumulado do resumo mensal', () {
      final previousTransaction = createTransaction(
        id: 'previous-001',
        categoryId: 'salary',
        description: 'Receita anterior',
        amountInCents: 100000,
        type: TransactionType.income,
        date: DateTime(2026, 11, 20),
      );

      final customContainer = createContainer(
        transactionState: AsyncData([...transactions, previousTransaction]),
      );

      addTearDown(customContainer.dispose);

      final summary = customContainer.read(financialSummaryProvider);

      expect(summary.totalIncome, 7500);
      expect(summary.totalExpenses, 2650);
      expect(summary.monthlyBalance, 4850);
      expect(summary.balance, 5850);
      expect(summary.savingsRate, closeTo(64.6667, 0.001));
    });

    test('Retorna dashboard vazio quando não há transações', () {
      final customContainer = createContainer(
        transactionState: const AsyncData(<FinancialTransaction>[]),
      );

      addTearDown(customContainer.dispose);

      final data = customContainer.read(dashboardDataProvider).requireValue;

      expect(data.summary.totalIncome, 0);
      expect(data.summary.totalExpenses, 0);
      expect(data.summary.balance, 0);
      expect(data.summary.savingsRate, 0);
      expect(data.monthlyBalances.length, 6);
      expect(data.categoryExpenses, isEmpty);
      expect(data.recentTransactions, isEmpty);
    });

    test('Propaga carregamento das transações', () {
      final customContainer = createContainer(
        transactionState: const AsyncLoading<List<FinancialTransaction>>(),
      );

      addTearDown(customContainer.dispose);

      final dashboard = customContainer.read(dashboardDataProvider);

      expect(dashboard.isLoading, isTrue);
      expect(dashboard.hasValue, isFalse);
    });

    test('Propaga carregamento das categorias', () {
      final customContainer = createContainer(
        categoryState: const AsyncLoading<List<FinancialCategory>>(),
      );

      addTearDown(customContainer.dispose);

      final dashboard = customContainer.read(dashboardDataProvider);

      expect(dashboard.isLoading, isTrue);
    });

    test('Propaga erro das transações', () {
      final error = StateError('Falha nas transações');

      final customContainer = createContainer(
        transactionState: AsyncError(error, StackTrace.current),
      );

      addTearDown(customContainer.dispose);

      final dashboard = customContainer.read(dashboardDataProvider);

      expect(dashboard.hasError, isTrue);
      expect(dashboard.error, same(error));
    });

    test('Propaga erro das categorias', () {
      final error = StateError('Falha nas categorias');

      final customContainer = createContainer(
        categoryState: AsyncError(error, StackTrace.current),
      );

      addTearDown(customContainer.dispose);

      final dashboard = customContainer.read(dashboardDataProvider);

      expect(dashboard.hasError, isTrue);
      expect(dashboard.error, same(error));
    });

    test('Calcula os seis meses atravessando a mudança de ano', () {
      final customContainer = createContainer(date: DateTime(2027, 1, 15));

      addTearDown(customContainer.dispose);

      final balances = customContainer.read(monthlyBalancesProvider);

      expect(balances.map((month) => month.month).toList(), [
        'Ago',
        'Set',
        'Out',
        'Nov',
        'Dez',
        'Jan',
      ]);

      expect(balances[4].income, 7500);
      expect(balances[4].expenses, 2650);
      expect(balances.last.income, 0);
      expect(balances.last.expenses, 0);
    });

    test('Limita as transações recentes a cinco registros', () {
      final extraTransaction = createTransaction(
        id: 'extra-001',
        categoryId: 'food',
        description: 'Padaria',
        amountInCents: 2500,
        type: TransactionType.expense,
        date: DateTime(2026, 12, 13),
      );

      final customContainer = createContainer(
        transactionState: AsyncData([...transactions, extraTransaction]),
      );

      addTearDown(customContainer.dispose);

      final recent = customContainer.read(recentTransactionsProvider);

      expect(recent.length, 5);

      expect(
        recent.any((transaction) => transaction.id == 'extra-001'),
        isFalse,
      );
    });
  });
}
