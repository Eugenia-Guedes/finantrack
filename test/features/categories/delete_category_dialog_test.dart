import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:finantrack/features/categories/domain/models/financial_category.dart';
import 'package:finantrack/features/categories/presentation/widgets/delete_category_dialog.dart';
import 'package:finantrack/features/transactions/domain/models/transaction_type.dart';

void main() {
  const customCategory = FinancialCategory(
    id: 'custom-001',
    userId: 'test-user-001',
    name: 'Academia',
    type: TransactionType.expense,
    icon: 'fitness_center',
    color: '#8B5CF6',
  );

  const defaultCategory = FinancialCategory(
    id: 'default-001',
    userId: 'test-user-001',
    name: 'Salário',
    type: TransactionType.income,
    icon: 'wallet',
    color: '#10B981',
    isDefault: true,
  );

  Future<void> openDialog(
    WidgetTester tester, {
    FinancialCategory category = customCategory,
    ValueChanged<bool>? onResult,
    double width = 800,
    double height = 600,
    bool dark = false,
  }) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = Size(width, height);

    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(
          useMaterial3: true,
          brightness: dark ? Brightness.dark : Brightness.light,
        ),
        home: Scaffold(
          body: Builder(
            builder: (context) {
              return Center(
                child: FilledButton(
                  onPressed: () async {
                    final result = await DeleteCategoryDialog.show(
                      context,
                      category,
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

  testWidgets('displays confirmation title', (tester) async {
    await openDialog(tester);

    expect(find.text('Excluir categoria?'), findsOneWidget);
  });

  testWidgets('displays category information', (tester) async {
    await openDialog(tester);

    expect(find.text('Academia'), findsOneWidget);
    expect(find.text('Despesa'), findsOneWidget);
  });

  testWidgets('displays irreversible action warning', (tester) async {
    await openDialog(tester);

    expect(find.text('Esta ação não poderá ser desfeita.'), findsOneWidget);
  });

  testWidgets('displays linked records warning', (tester) async {
    await openDialog(tester);

    expect(
      find.textContaining('Categorias vinculadas a transações'),
      findsOneWidget,
    );
  });

  testWidgets('displays cancel and delete buttons', (tester) async {
    await openDialog(tester);

    expect(find.text('Cancelar'), findsOneWidget);
    expect(find.text('Excluir'), findsOneWidget);
  });

  testWidgets('returns true after confirmation', (tester) async {
    bool? result;

    await openDialog(tester, onResult: (value) => result = value);

    await tester.tap(
      find.byKey(const ValueKey('confirm-delete-category-button')),
    );

    await tester.pumpAndSettle();

    expect(result, isTrue);
    expect(find.byType(AlertDialog), findsNothing);
  });

  testWidgets('returns false after cancellation', (tester) async {
    bool? result;

    await openDialog(tester, onResult: (value) => result = value);

    await tester.tap(find.text('Cancelar'));
    await tester.pumpAndSettle();

    expect(result, isFalse);
    expect(find.byType(AlertDialog), findsNothing);
  });

  testWidgets('returns false when dismissed', (tester) async {
    bool? result;

    await openDialog(tester, onResult: (value) => result = value);

    await tester.tapAt(const Offset(5, 5));
    await tester.pumpAndSettle();

    expect(result, isFalse);
  });

  testWidgets('prevents deletion of default category', (tester) async {
    bool? result;

    await openDialog(
      tester,
      category: defaultCategory,
      onResult: (value) => result = value,
    );

    expect(result, isFalse);
    expect(find.byType(AlertDialog), findsNothing);
  });

  testWidgets('supports narrow mobile screen', (tester) async {
    await openDialog(tester, width: 320, height: 568);

    expect(find.byType(AlertDialog), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('supports dark theme', (tester) async {
    await openDialog(tester, dark: true);

    expect(find.byType(AlertDialog), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
