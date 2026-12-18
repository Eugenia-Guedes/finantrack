import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:finantrack/features/transactions/domain/models/financial_transaction.dart';
import 'package:finantrack/features/transactions/domain/models/transaction_type.dart';
import 'package:finantrack/features/transactions/presentation/widgets/delete_transaction_dialog.dart';

void main() {
  FinancialTransaction createTransaction({
    TransactionType type = TransactionType.expense,
  }) {
    return FinancialTransaction(
      id: 'transaction-001',
      userId: 'test-user-001',
      categoryId: 'category-001',
      description: 'Supermercado',
      amountInCents: 40000,
      type: type,
      transactionDate: DateTime(2026, 12, 17),
      createdAt: DateTime.utc(2026, 12, 17),
      updatedAt: DateTime.utc(2026, 12, 17),
    );
  }

  Future<void> openDialog(
    WidgetTester tester, {
    TransactionType type = TransactionType.expense,
    ValueChanged<bool>? onResult,
  }) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) {
              return Center(
                child: ElevatedButton(
                  onPressed: () async {
                    final result = await DeleteTransactionDialog.show(
                      context,
                      createTransaction(type: type),
                    );

                    onResult?.call(result);
                  },
                  child: const Text('Abrir diálogo'),
                ),
              );
            },
          ),
        ),
      ),
    );

    await tester.tap(find.text('Abrir diálogo'));

    await tester.pumpAndSettle();
  }

  group('DeleteTransactionDialog', () {
    testWidgets('Exibe título de confirmação', (tester) async {
      await openDialog(tester);

      expect(find.text('Excluir transação?'), findsOneWidget);
    });

    testWidgets('Exibe descrição da transação', (tester) async {
      await openDialog(tester);

      expect(find.text('Supermercado'), findsOneWidget);
    });

    testWidgets('Exibe data da transação', (tester) async {
      await openDialog(tester);

      expect(find.text('Data: 17/12/2026'), findsOneWidget);
    });

    testWidgets('Informa que a exclusão é irreversível', (tester) async {
      await openDialog(tester);

      expect(find.text('Esta ação não poderá ser desfeita.'), findsOneWidget);
    });

    testWidgets('Exibe valor negativo para despesa', (tester) async {
      await openDialog(tester);

      expect(find.textContaining('− R\$'), findsOneWidget);
    });

    testWidgets('Cancelar retorna false', (tester) async {
      bool? result;

      await openDialog(tester, onResult: (value) => result = value);

      await tester.tap(find.text('Cancelar'));

      await tester.pumpAndSettle();

      expect(result, isFalse);

      expect(find.byType(AlertDialog), findsNothing);
    });

    testWidgets('Confirmar exclusão retorna true', (tester) async {
      bool? result;

      await openDialog(tester, onResult: (value) => result = value);

      await tester.tap(find.text('Excluir'));

      await tester.pumpAndSettle();

      expect(result, isTrue);

      expect(find.byType(AlertDialog), findsNothing);
    });
  });
}
