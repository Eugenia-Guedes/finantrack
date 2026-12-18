import 'package:flutter_test/flutter_test.dart';

import 'package:finantrack/features/transactions/domain/models/financial_transaction.dart';
import 'package:finantrack/features/transactions/domain/models/transaction_input.dart';
import 'package:finantrack/features/transactions/domain/models/transaction_type.dart';

void main() {
  TransactionInput createInput({
    String description = 'Supermercado',
    int amountInCents = 15075,
    TransactionType type = TransactionType.expense,
    String? notes = 'Compras da semana',
  }) {
    return TransactionInput(
      categoryId: 'category-001',
      description: description,
      amountInCents: amountInCents,
      type: type,
      transactionDate: DateTime(2026, 12, 17),
      notes: notes,
    );
  }

  group('TransactionInput', () {
    test('Cria entrada de transação corretamente', () {
      final input = createInput();

      expect(input.categoryId, 'category-001');
      expect(input.description, 'Supermercado');
      expect(input.amountInCents, 15075);
      expect(input.type, TransactionType.expense);
    });

    test('Converte centavos em valor monetário', () {
      final input = createInput();

      expect(input.amount, 150.75);
    });

    test('Converte entrada em JSON para PostgreSQL', () {
      final input = createInput();

      expect(input.toJson(), {
        'category_id': 'category-001',
        'description': 'Supermercado',
        'amount': 150.75,
        'type': 'expense',
        'transaction_date': '2026-12-17',
        'notes': 'Compras da semana',
      });
    });

    test('Remove espaços da descrição', () {
      final input = createInput(description: '  Supermercado  ');

      expect(input.toJson()['description'], 'Supermercado');
    });

    test('Remove espaços das observações', () {
      final input = createInput(notes: '  Compras da semana  ');

      expect(input.toJson()['notes'], 'Compras da semana');
    });

    test('Converte observações vazias em null', () {
      final input = createInput(notes: '');

      expect(input.toJson()['notes'], isNull);
    });

    test('Converte observações com espaços em null', () {
      final input = createInput(notes: '   ');

      expect(input.toJson()['notes'], isNull);
    });

    test('Aceita observações nulas', () {
      final input = createInput(notes: null);

      expect(input.toJson()['notes'], isNull);
    });

    test('Converte receita corretamente', () {
      final input = createInput(
        type: TransactionType.income,
        amountInCents: 750000,
      );

      expect(input.toJson()['type'], 'income');
      expect(input.toJson()['amount'], 7500);
    });

    test('Não inclui campos gerenciados pelo servidor', () {
      final json = createInput().toJson();

      expect(json.containsKey('id'), isFalse);
      expect(json.containsKey('user_id'), isFalse);
      expect(json.containsKey('created_at'), isFalse);
      expect(json.containsKey('updated_at'), isFalse);
    });

    test('Cria entrada a partir de transação existente', () {
      final transaction = FinancialTransaction(
        id: 'transaction-001',
        userId: 'user-001',
        categoryId: 'category-001',
        description: 'Supermercado',
        amountInCents: 15075,
        type: TransactionType.expense,
        transactionDate: DateTime(2026, 12, 17),
        notes: 'Compras da semana',
        createdAt: DateTime.utc(2026, 12, 17),
        updatedAt: DateTime.utc(2026, 12, 17),
      );

      final input = TransactionInput.fromTransaction(transaction);

      expect(input.categoryId, transaction.categoryId);
      expect(input.description, transaction.description);
      expect(input.amountInCents, transaction.amountInCents);
      expect(input.type, transaction.type);
      expect(input.transactionDate, transaction.transactionDate);
      expect(input.notes, transaction.notes);
    });

    test('Preserva valores pequenos em centavos', () {
      final input = createInput(amountInCents: 1);

      expect(input.amount, 0.01);
      expect(input.toJson()['amount'], 0.01);
    });
  });
}
