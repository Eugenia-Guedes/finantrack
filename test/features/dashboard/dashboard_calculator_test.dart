import 'package:flutter_test/flutter_test.dart';

import 'package:finantrack/features/categories/domain/models/financial_category.dart';
import 'package:finantrack/features/dashboard/domain/models/dashboard_data.dart';
import 'package:finantrack/features/dashboard/domain/services/dashboard_calculator.dart';
import 'package:finantrack/features/transactions/domain/models/financial_transaction.dart';
import 'package:finantrack/features/transactions/domain/models/transaction_type.dart';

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
      id: 'invalid-color',
      userId: userId,
      name: 'Outros',
      type: TransactionType.expense,
      icon: 'category',
      color: 'invalid',
    ),
  ];

  FinancialTransaction createTransaction({
    String id = 'transaction-001',
    String categoryId = 'food',
    String description = 'Transação de teste',
    int amountInCents = 10000,
    TransactionType type = TransactionType.expense,
    DateTime? date,
    DateTime? createdAt,
  }) {
    final transactionDate = date ?? referenceDate;
    final timestamp = createdAt ?? transactionDate.toUtc();

    return FinancialTransaction(
      id: id,
      userId: userId,
      categoryId: categoryId,
      description: description,
      amountInCents: amountInCents,
      type: type,
      transactionDate: transactionDate,
      createdAt: timestamp,
      updatedAt: timestamp,
    );
  }

  DashboardData calculate(
    List<FinancialTransaction> transactions, {
    DateTime? date,
    List<FinancialCategory>? customCategories,
  }) {
    return DashboardCalculator.calculate(
      transactions: transactions,
      categories: customCategories ?? categories,
      referenceDate: date ?? referenceDate,
    );
  }

  group('DashboardCalculator - Resumo financeiro', () {
    test('Retorna valores zerados sem transações', () {
      final result = calculate([]);

      expect(result.summary.totalIncome, 0);
      expect(result.summary.totalExpenses, 0);
      expect(result.summary.balance, 0);
      expect(result.summary.savingsRate, 0);
    });

    test('Calcula corretamente somente receitas', () {
      final result = calculate([
        createTransaction(
          categoryId: 'salary',
          amountInCents: 750000,
          type: TransactionType.income,
        ),
      ]);

      expect(result.summary.totalIncome, 7500);
      expect(result.summary.totalExpenses, 0);
      expect(result.summary.balance, 7500);
      expect(result.summary.savingsRate, 100);
    });

    test('Calcula corretamente somente despesas', () {
      final result = calculate([createTransaction(amountInCents: 40000)]);

      expect(result.summary.totalIncome, 0);
      expect(result.summary.totalExpenses, 400);
      expect(result.summary.balance, -400);
      expect(result.summary.savingsRate, 0);
    });

    test('Calcula saldo negativo quando despesas superam receitas', () {
      final result = calculate([
        createTransaction(
          id: 'income-001',
          categoryId: 'salary',
          amountInCents: 100000,
          type: TransactionType.income,
        ),
        createTransaction(id: 'expense-001', amountInCents: 150000),
      ]);

      expect(result.summary.balance, -500);
      expect(result.summary.savingsRate, -50);
    });

    test('Calcula saldo zero quando receitas e despesas são iguais', () {
      final result = calculate([
        createTransaction(
          id: 'income-001',
          categoryId: 'salary',
          amountInCents: 100000,
          type: TransactionType.income,
        ),
        createTransaction(id: 'expense-001', amountInCents: 100000),
      ]);

      expect(result.summary.balance, 0);
      expect(result.summary.savingsRate, 0);
    });

    test('Preserva precisão monetária em centavos', () {
      final result = calculate([
        createTransaction(id: 'expense-001', amountInCents: 10),
        createTransaction(id: 'expense-002', amountInCents: 20),
        createTransaction(id: 'expense-003', amountInCents: 30),
      ]);

      expect(result.summary.totalExpenses, 0.60);
      expect(result.summary.balance, -0.60);
    });

    test('Separa saldo acumulado do saldo mensal', () {
      final result = calculate([
        createTransaction(
          id: 'income-001',
          categoryId: 'salary',
          amountInCents: 500000,
          type: TransactionType.income,
          date: DateTime(2026, 11, 20),
        ),
        createTransaction(
          id: 'income-002',
          categoryId: 'salary',
          amountInCents: 300000,
          type: TransactionType.income,
        ),
        createTransaction(id: 'expense-001', amountInCents: 100000),
      ]);

      expect(result.summary.totalIncome, 3000);
      expect(result.summary.totalExpenses, 1000);
      expect(result.summary.monthlyBalance, 2000);
      expect(result.summary.balance, 7000);
      expect(result.summary.savingsRate, closeTo(66.6667, 0.001));
    });
  });

  group('DashboardCalculator - Evolução mensal', () {
    test('Retorna exatamente seis meses', () {
      final result = calculate([]);

      expect(result.monthlyBalances.length, 6);
    });

    test('Retorna meses na ordem cronológica correta', () {
      final result = calculate([]);

      expect(result.monthlyBalances.map((month) => month.month).toList(), [
        'Jul',
        'Ago',
        'Set',
        'Out',
        'Nov',
        'Dez',
      ]);
    });

    test('Agrupa receitas e despesas no mês correto', () {
      final result = calculate([
        createTransaction(
          id: 'income-001',
          categoryId: 'salary',
          amountInCents: 500000,
          type: TransactionType.income,
          date: DateTime(2026, 10, 15),
        ),
        createTransaction(
          id: 'expense-001',
          amountInCents: 100000,
          date: DateTime(2026, 10, 20),
        ),
      ]);

      final october = result.monthlyBalances.firstWhere(
        (month) => month.month == 'Out',
      );

      expect(october.income, 5000);
      expect(october.expenses, 1000);
      expect(october.balance, 4000);
    });

    test('Exclui meses anteriores ao intervalo do gráfico', () {
      final result = calculate([
        createTransaction(amountInCents: 100000, date: DateTime(2026, 6, 15)),
      ]);

      for (final month in result.monthlyBalances) {
        expect(month.income, 0);
        expect(month.expenses, 0);
      }

      expect(result.summary.balance, -1000);
    });

    test('Agrupa corretamente meses de anos diferentes', () {
      final result = calculate([
        createTransaction(amountInCents: 20000, date: DateTime(2026, 12, 20)),
      ], date: DateTime(2027, 2, 10));

      expect(result.monthlyBalances.map((month) => month.month).toList(), [
        'Set',
        'Out',
        'Nov',
        'Dez',
        'Jan',
        'Fev',
      ]);

      expect(result.monthlyBalances[3].expenses, 200);
    });
  });

  group('DashboardCalculator - Categorias', () {
    test('Agrupa despesas da mesma categoria', () {
      final result = calculate([
        createTransaction(id: 'expense-001', amountInCents: 15000),
        createTransaction(id: 'expense-002', amountInCents: 25000),
      ]);

      expect(result.categoryExpenses.length, 1);
      expect(result.categoryExpenses.first.name, 'Alimentação');
      expect(result.categoryExpenses.first.amount, 400);
    });

    test('Não inclui receitas no gráfico de despesas', () {
      final result = calculate([
        createTransaction(
          categoryId: 'salary',
          amountInCents: 500000,
          type: TransactionType.income,
        ),
      ]);

      expect(result.categoryExpenses, isEmpty);
    });

    test('Não inclui despesas de meses anteriores', () {
      final result = calculate([
        createTransaction(amountInCents: 50000, date: DateTime(2026, 11, 15)),
      ]);

      expect(result.categoryExpenses, isEmpty);
      expect(result.summary.totalExpenses, 0);
      expect(result.summary.balance, -500);
    });

    test('Ordena categorias pelo maior valor', () {
      final result = calculate([
        createTransaction(
          id: 'expense-001',
          categoryId: 'food',
          amountInCents: 20000,
        ),
        createTransaction(
          id: 'expense-002',
          categoryId: 'transport',
          amountInCents: 50000,
        ),
      ]);

      expect(result.categoryExpenses.first.name, 'Transporte');

      expect(result.categoryExpenses.first.amount, 500);
      expect(result.categoryExpenses.last.amount, 200);
    });

    test('Converte corretamente a cor hexadecimal', () {
      final result = calculate([createTransaction()]);

      expect(result.categoryExpenses.first.colorValue, 0xFF3B82F6);
    });

    test('Utiliza cor padrão quando hexadecimal é inválido', () {
      final result = calculate([
        createTransaction(categoryId: 'invalid-color'),
      ]);

      expect(result.categoryExpenses.first.colorValue, 0xFF94A3B8);
    });

    test('Trata categorias desconhecidas sem falhar', () {
      final result = calculate([
        createTransaction(categoryId: 'unknown-category'),
      ]);

      expect(result.categoryExpenses.first.name, 'Categoria desconhecida');

      expect(result.categoryExpenses.first.colorValue, 0xFF94A3B8);

      expect(
        result.recentTransactions.first.category,
        'Categoria desconhecida',
      );
    });
  });

  group('DashboardCalculator - Transações recentes', () {
    test('Ordena registros e limita a cinco sem alterar a lista original', () {
      final transactions = List.generate(
        8,
        (index) => createTransaction(
          id: 'transaction-$index',
          description: 'Transação $index',
          date: DateTime(2026, 12, index + 1),
        ),
      );

      final originalIds = transactions
          .map((transaction) => transaction.id)
          .toList();

      final result = calculate(transactions);

      expect(result.recentTransactions.length, 5);

      expect(
        result.recentTransactions.map((transaction) => transaction.id).toList(),
        [
          'transaction-7',
          'transaction-6',
          'transaction-5',
          'transaction-4',
          'transaction-3',
        ],
      );

      expect(
        transactions.map((transaction) => transaction.id).toList(),
        originalIds,
      );
    });
  });

  group('DashboardCalculator - Identidade visual das categorias', () {
    test('Propaga nome ícone e cor de uma categoria de despesa', () {
      final result = calculate([createTransaction()]);

      final transaction = result.recentTransactions.single;

      expect(transaction.category, 'Alimentação');
      expect(transaction.categoryIcon, 'restaurant');
      expect(transaction.categoryColor, '#3B82F6');
      expect(transaction.amount, 100);
      expect(transaction.isExpense, isTrue);
    });

    test('Propaga identidade visual de uma categoria de receita', () {
      final result = calculate([
        createTransaction(
          categoryId: 'salary',
          amountInCents: 750000,
          type: TransactionType.income,
        ),
      ]);

      final transaction = result.recentTransactions.single;

      expect(transaction.category, 'Salário');
      expect(transaction.categoryIcon, 'wallet');
      expect(transaction.categoryColor, '#10B981');
      expect(transaction.amount, 7500);
      expect(transaction.isIncome, isTrue);
    });

    test('Utiliza identidade visual padrão para categoria desconhecida', () {
      final result = calculate([
        createTransaction(categoryId: 'unknown-category'),
      ]);

      final transaction = result.recentTransactions.single;

      expect(transaction.category, 'Categoria desconhecida');
      expect(transaction.categoryIcon, 'category');
      expect(transaction.categoryColor, '#94A3B8');
    });

    test('Reflete alterações de nome ícone e cor da categoria', () {
      final transactions = [createTransaction()];

      final before = calculate(transactions);

      const updatedCategory = FinancialCategory(
        id: 'food',
        userId: userId,
        name: 'Restaurantes',
        type: TransactionType.expense,
        icon: 'restaurant_menu',
        color: '#8B5CF6',
      );

      final after = calculate(
        transactions,
        customCategories: [updatedCategory],
      );

      expect(before.recentTransactions.single.category, 'Alimentação');

      final updated = after.recentTransactions.single;

      expect(updated.category, 'Restaurantes');
      expect(updated.categoryIcon, 'restaurant_menu');
      expect(updated.categoryColor, '#8B5CF6');

      expect(after.categoryExpenses.single.name, 'Restaurantes');
      expect(after.categoryExpenses.single.colorValue, 0xFF8B5CF6);
    });

    test('Personalização não altera resultados financeiros', () {
      final transactions = [
        createTransaction(
          id: 'income-001',
          categoryId: 'salary',
          amountInCents: 750000,
          type: TransactionType.income,
        ),
        createTransaction(id: 'expense-001', amountInCents: 40000),
      ];

      final before = calculate(transactions);

      const updatedCategory = FinancialCategory(
        id: 'food',
        userId: userId,
        name: 'Refeições',
        type: TransactionType.expense,
        icon: 'restaurant',
        color: '#8B5CF6',
      );

      final after = calculate(
        transactions,
        customCategories: [categories.first, updatedCategory],
      );

      expect(after.summary.totalIncome, before.summary.totalIncome);
      expect(after.summary.totalExpenses, before.summary.totalExpenses);
      expect(after.summary.balance, before.summary.balance);
      expect(after.summary.monthlyBalance, before.summary.monthlyBalance);
      expect(after.summary.savingsRate, before.summary.savingsRate);

      expect(
        after.categoryExpenses.single.amount,
        before.categoryExpenses.single.amount,
      );

      for (var index = 0; index < before.monthlyBalances.length; index++) {
        expect(
          after.monthlyBalances[index].income,
          before.monthlyBalances[index].income,
        );

        expect(
          after.monthlyBalances[index].expenses,
          before.monthlyBalances[index].expenses,
        );
      }
    });

    test('Categorias diferentes mantêm suas identidades individuais', () {
      final result = calculate([
        createTransaction(id: 'food-001', categoryId: 'food'),
        createTransaction(id: 'transport-001', categoryId: 'transport'),
      ]);

      final transactions = {
        for (final transaction in result.recentTransactions)
          transaction.id: transaction,
      };

      expect(transactions['food-001']!.categoryIcon, 'restaurant');
      expect(transactions['food-001']!.categoryColor, '#3B82F6');

      expect(transactions['transport-001']!.categoryIcon, 'directions_car');

      expect(transactions['transport-001']!.categoryColor, '#F59E0B');
    });
  });
}
