import 'financial_transaction.dart';

class TransactionSummary {
  final int incomeInCents;
  final int expensesInCents;
  final int incomeCount;
  final int expenseCount;

  const TransactionSummary({
    this.incomeInCents = 0,
    this.expensesInCents = 0,
    this.incomeCount = 0,
    this.expenseCount = 0,
  });

  int get balanceInCents => incomeInCents - expensesInCents;

  int get transactionCount => incomeCount + expenseCount;

  double get income => incomeInCents / 100;

  double get expenses => expensesInCents / 100;

  double get balance => balanceInCents / 100;

  double get savingsRate {
    if (incomeInCents <= 0) {
      return 0;
    }

    return balanceInCents / incomeInCents * 100;
  }

  bool get hasPositiveBalance => balanceInCents > 0;

  bool get hasNegativeBalance => balanceInCents < 0;

  factory TransactionSummary.fromTransactions(
    Iterable<FinancialTransaction> transactions,
  ) {
    var income = 0;
    var expenses = 0;
    var incomeCount = 0;
    var expenseCount = 0;

    for (final transaction in transactions) {
      if (transaction.isIncome) {
        income += transaction.amountInCents;
        incomeCount++;
      } else {
        expenses += transaction.amountInCents;
        expenseCount++;
      }
    }

    return TransactionSummary(
      incomeInCents: income,
      expensesInCents: expenses,
      incomeCount: incomeCount,
      expenseCount: expenseCount,
    );
  }
}
