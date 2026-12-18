import 'package:flutter_test/flutter_test.dart';

import 'package:finantrack/features/transactions/domain/models/financial_transaction.dart';
import 'package:finantrack/features/transactions/domain/models/transaction_type.dart';

void main() {
  final json = <String, dynamic>{
    'id': 'transaction-001',
    'user_id': 'user-001',
    'category_id': 'category-001',
    'description': 'Supermercado',
    'amount': 150.75,
    'type': 'expense',
    'transaction_date': '2026-12-17',
    'notes': 'Compras da semana',
    'created_at': '2026-12-17T10:00:00.000Z',
    'updated_at': '2026-12-17T10:00:00.000Z',
  };

  final transaction = FinancialTransaction.fromJson(json);

  group('TransactionType', () {
    test('Identifica tipo receita', () {
      expect(TransactionType.income.isIncome, isTrue);
      expect(TransactionType.income.isExpense, isFalse);
    });

    test('Identifica tipo despesa', () {
      expect(TransactionType.expense.isExpense, isTrue);
      expect(TransactionType.expense.isIncome, isFalse);
    });

    test('Apresenta labels em português', () {
      expect(TransactionType.income.label, 'Receita');
      expect(TransactionType.expense.label, 'Despesa');
    });

    test('Apresenta valores compatíveis com PostgreSQL', () {
      expect(TransactionType.income.databaseValue, 'income');

      expect(TransactionType.expense.databaseValue, 'expense');
    });

    test('Converte strings em tipos de transação', () {
      expect(TransactionType.fromString('income'), TransactionType.income);

      expect(TransactionType.fromString('expense'), TransactionType.expense);
    });

    test('Rejeita tipo de transação inválido', () {
      expect(
        () => TransactionType.fromString('invalid'),
        throwsFormatException,
      );
    });
  });

  group('FinancialTransaction', () {
    test('Converte JSON em transação', () {
      expect(transaction.id, 'transaction-001');
      expect(transaction.userId, 'user-001');
      expect(transaction.categoryId, 'category-001');
      expect(transaction.description, 'Supermercado');
      expect(transaction.notes, 'Compras da semana');
    });

    test('Converte valor monetário em centavos', () {
      expect(transaction.amountInCents, 15075);
    });

    test('Converte centavos em valor monetário', () {
      expect(transaction.amount, 150.75);
    });

    test('Identifica transação de despesa', () {
      expect(transaction.isExpense, isTrue);
      expect(transaction.isIncome, isFalse);
    });

    test('Despesa possui valor negativo nos cálculos', () {
      expect(transaction.signedAmountInCents, -15075);
      expect(transaction.signedAmount, -150.75);
    });

    test('Receita possui valor positivo nos cálculos', () {
      final income = FinancialTransaction.fromJson({
        ...json,
        'type': 'income',
        'amount': 7500,
      });

      expect(income.isIncome, isTrue);
      expect(income.signedAmountInCents, 750000);
      expect(income.signedAmount, 7500);
    });

    test('Converte transação em JSON', () {
      expect(transaction.toJson(), json);
    });

    test('Aceita observações nulas', () {
      final result = FinancialTransaction.fromJson({...json, 'notes': null});

      expect(result.notes, isNull);
    });

    test('Formata data no padrão PostgreSQL', () {
      expect(
        FinancialTransaction.formatDate(DateTime(2026, 1, 5)),
        '2026-01-05',
      );
    });

    test('Preserva a data da transação', () {
      expect(transaction.transactionDate, DateTime(2026, 12, 17));
    });

    test('Preserva datas de criação e atualização', () {
      expect(transaction.createdAt, DateTime.utc(2026, 12, 17, 10));

      expect(transaction.updatedAt, DateTime.utc(2026, 12, 17, 10));
    });

    test('Transações equivalentes possuem igualdade', () {
      final result = FinancialTransaction.fromJson(json);

      expect(result, transaction);
      expect(result.hashCode, transaction.hashCode);
    });

    test('Transações diferentes não são iguais', () {
      final result = FinancialTransaction.fromJson({...json, 'amount': 200.00});

      expect(result == transaction, isFalse);
    });

    test('Realiza cálculos precisos em centavos', () {
      final first = FinancialTransaction.fromJson({...json, 'amount': 0.10});

      final second = FinancialTransaction.fromJson({...json, 'amount': 0.20});

      expect(first.amountInCents + second.amountInCents, 30);
    });

    test('Calcula saldo entre receitas e despesas', () {
      final income = FinancialTransaction.fromJson({
        ...json,
        'type': 'income',
        'amount': 1000.00,
      });

      final expense = FinancialTransaction.fromJson({
        ...json,
        'type': 'expense',
        'amount': 350.25,
      });

      final balance = income.signedAmountInCents + expense.signedAmountInCents;

      expect(balance, 64975);
    });
  });
}
