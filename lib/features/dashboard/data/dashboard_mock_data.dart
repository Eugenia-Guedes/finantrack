import '../domain/models/financial_summary.dart';
import '../domain/models/monthly_balance.dart';
import '../domain/models/category_expense.dart';
import '../domain/models/recent_transaction.dart';

class DashboardMockData {
  DashboardMockData._();

  static const summary = FinancialSummary(
    totalIncome: 7500,
    totalExpenses: 2650,
  );

  static const monthlyBalances = <MonthlyBalance>[
    MonthlyBalance(month: 'Jul', income: 4200, expenses: 2800),
    MonthlyBalance(month: 'Ago', income: 5300, expenses: 3100),
    MonthlyBalance(month: 'Set', income: 4800, expenses: 2900),
    MonthlyBalance(month: 'Out', income: 6500, expenses: 3400),
    MonthlyBalance(month: 'Nov', income: 6100, expenses: 3000),
    MonthlyBalance(month: 'Dez', income: 7500, expenses: 2650),
  ];

  static const categoryExpenses = <CategoryExpense>[
    CategoryExpense(name: 'Moradia', amount: 1060, colorValue: 0xFF059669),
    CategoryExpense(
      name: 'Alimentação',
      amount: 662.50,
      colorValue: 0xFF3B82F6,
    ),
    CategoryExpense(name: 'Transporte', amount: 530, colorValue: 0xFFF59E0B),
    CategoryExpense(name: 'Outros', amount: 397.50, colorValue: 0xFF8B5CF6),
  ];

  static final recentTransactions = <RecentTransaction>[
    RecentTransaction(
      id: '1',
      description: 'Salário',
      category: 'Receitas',
      amount: 7500,
      date: DateTime(2026, 12, 15),
      type: TransactionType.income,
    ),
    RecentTransaction(
      id: '2',
      description: 'Supermercado',
      category: 'Alimentação',
      amount: 350,
      date: DateTime(2026, 12, 14),
      type: TransactionType.expense,
    ),
    RecentTransaction(
      id: '3',
      description: 'Combustível',
      category: 'Transporte',
      amount: 200,
      date: DateTime(2026, 12, 13),
      type: TransactionType.expense,
    ),
    RecentTransaction(
      id: '4',
      description: 'Internet',
      category: 'Moradia',
      amount: 120,
      date: DateTime(2026, 12, 12),
      type: TransactionType.expense,
    ),
    RecentTransaction(
      id: '5',
      description: 'Restaurante',
      category: 'Alimentação',
      amount: 150,
      date: DateTime(2026, 12, 11),
      type: TransactionType.expense,
    ),
  ];
}
