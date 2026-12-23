import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:finantrack/features/auth/domain/models/auth_user.dart';
import 'package:finantrack/features/auth/presentation/providers/auth_provider.dart';
import 'package:finantrack/features/categories/domain/models/financial_category.dart';
import 'package:finantrack/features/categories/presentation/providers/category_provider.dart';
import 'package:finantrack/features/transactions/domain/models/financial_transaction.dart';
import 'package:finantrack/features/transactions/domain/models/transaction_type.dart';
import 'package:finantrack/features/transactions/presentation/providers/transaction_provider.dart';
import 'package:finantrack/features/transactions/presentation/transactions_screen.dart';
import 'package:finantrack/features/transactions/presentation/screens/transaction_form_screen.dart';
import 'package:finantrack/features/transactions/presentation/widgets/transaction_list_item.dart';

import 'fakes/fake_transaction_repository.dart';

final screenTestSessionProvider =
    NotifierProvider<ScreenTestSessionNotifier, AuthUser?>(
      ScreenTestSessionNotifier.new,
    );

class ScreenTestSessionNotifier extends Notifier<AuthUser?> {
  @override
  AuthUser? build() => null;

  void setUser(AuthUser? user) {
    state = user;
  }
}

void main() {
  late FakeTransactionRepository repository;

  const user = AuthUser(
    id: 'test-user-001',
    email: 'teste@example.com',
    fullName: 'Usuario A',
    isEmailVerified: true,
  );

  const otherUser = AuthUser(
    id: 'test-user-002',
    email: 'outro@example.com',
    fullName: 'Usuario B',
    isEmailVerified: true,
  );

  const categories = <FinancialCategory>[
    FinancialCategory(
      id: 'food',
      userId: 'test-user-001',
      name: 'Alimentação',
      type: TransactionType.expense,
      icon: 'restaurant',
      color: '#3B82F6',
    ),
    FinancialCategory(
      id: 'salary',
      userId: 'test-user-001',
      name: 'Salário',
      type: TransactionType.income,
      icon: 'wallet',
      color: '#10B981',
    ),
    FinancialCategory(
      id: 'foreign-category',
      userId: 'test-user-002',
      name: 'Transporte',
      type: TransactionType.expense,
      icon: 'directions_car',
      color: '#F59E0B',
    ),
  ];

  FinancialTransaction makeTransaction({
    required String id,
    required String userId,
    required String categoryId,
    required String description,
    required int amountInCents,
    required TransactionType type,
  }) {
    final date = DateTime(2026, 12, 17);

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

  List<FinancialTransaction> seedTransactions() {
    return [
      makeTransaction(
        id: 'expense-a',
        userId: user.id,
        categoryId: 'food',
        description: 'Supermercado A',
        amountInCents: 15075,
        type: TransactionType.expense,
      ),
      makeTransaction(
        id: 'income-a',
        userId: user.id,
        categoryId: 'salary',
        description: 'Salário mensal A',
        amountInCents: 500000,
        type: TransactionType.income,
      ),
      makeTransaction(
        id: 'expense-b',
        userId: otherUser.id,
        categoryId: 'foreign-category',
        description: 'Despesa privada B',
        amountInCents: 99999,
        type: TransactionType.expense,
      ),
    ];
  }

  Finder item(String id) => find.byKey(ValueKey(id));

  Future<void> settle(WidgetTester tester) async {
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pumpAndSettle();
  }

  Future<ProviderContainer> load(
    WidgetTester tester, {
    bool empty = false,
    bool authenticated = true,
  }) async {
    repository = FakeTransactionRepository();

    repository.userId = user.id;

    repository.seed(empty ? <FinancialTransaction>[] : seedTransactions());

    await tester.binding.setSurfaceSize(const Size(1280, 1200));

    final container = ProviderContainer(
      overrides: [
        currentUserProvider.overrideWith(
          (ref) => ref.watch(screenTestSessionProvider),
        ),
        transactionRepositoryProvider.overrideWithValue(repository),
        visibleCategoriesProvider.overrideWith((ref) {
          final currentUser = ref.watch(currentUserProvider);

          return AsyncData(
            categories
                .where((category) => category.userId == currentUser?.id)
                .toList(),
          );
        }),
      ],
    );

    container
        .read(screenTestSessionProvider.notifier)
        .setUser(authenticated ? user : null);

    addTearDown(() async {
      await tester.pumpWidget(const SizedBox.shrink());

      container.dispose();

      await tester.binding.setSurfaceSize(null);
    });

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(home: Scaffold(body: TransactionsScreen())),
      ),
    );

    await settle(tester);

    return container;
  }

  Future<void> changeSession(
    WidgetTester tester,
    ProviderContainer container,
    AuthUser? newUser,
  ) async {
    if (newUser != null) {
      repository.userId = newUser.id;
    }

    container.read(screenTestSessionProvider.notifier).setUser(newUser);

    await settle(tester);

    expect(container.read(currentUserProvider)?.id, newUser?.id);
  }

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await settle(tester);
  }

  Future<void> openMenu(WidgetTester tester, String id) async {
    final popup = find.descendant(
      of: item(id),
      matching: find.byWidgetPredicate((widget) => widget is PopupMenuButton),
    );

    await tap(tester, popup);
  }

  Future<void> openDeleteDialog(WidgetTester tester) async {
    await openMenu(tester, 'expense-a');

    await tap(tester, find.text('Excluir').last);

    expect(find.text('Excluir transação?'), findsOneWidget);
  }

  Future<void> confirmDelete(WidgetTester tester) async {
    await tap(
      tester,
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.text('Excluir'),
      ),
    );
  }

  void expectExpensePreserved() {
    expect(repository.deleteCalls, 0);

    expect(
      repository.transactions.any(
        (transaction) => transaction.id == 'expense-a',
      ),
      isTrue,
    );

    expect(find.text('Transação excluída com sucesso!'), findsNothing);
  }

  group('TransactionsScreen - Interface', () {
    testWidgets('shows only authenticated user transactions', (tester) async {
      await load(tester);

      expect(find.text('Minhas transações'), findsOneWidget);

      expect(item('expense-a'), findsOneWidget);
      expect(item('income-a'), findsOneWidget);
      expect(item('expense-b'), findsNothing);

      expect(find.byType(TransactionListItem), findsNWidgets(2));
    });

    testWidgets('shows empty state', (tester) async {
      await load(tester, empty: true);

      expect(find.text('Nenhuma transação cadastrada'), findsOneWidget);

      expect(find.byType(TransactionListItem), findsNothing);
    });
  });

  group('TransactionsScreen - Deletion', () {
    testWidgets('cancels deletion without changing data', (tester) async {
      await load(tester);

      await openDeleteDialog(tester);

      await tap(tester, find.text('Cancelar'));

      expectExpensePreserved();

      expect(item('expense-a'), findsOneWidget);
    });

    testWidgets('confirms deletion and refreshes list', (tester) async {
      await load(tester);

      await openDeleteDialog(tester);

      await confirmDelete(tester);

      expect(repository.deleteCalls, 1);
      expect(item('expense-a'), findsNothing);
      expect(item('income-a'), findsOneWidget);

      expect(find.text('Transação excluída com sucesso!'), findsOneWidget);

      expect(
        repository.transactions.any(
          (transaction) => transaction.id == 'expense-b',
        ),
        isTrue,
      );
    });
  });

  group('TransactionsScreen - Session protection', () {
    testWidgets('blocks deletion after logout', (tester) async {
      final container = await load(tester);

      await openDeleteDialog(tester);

      await changeSession(tester, container, null);

      await confirmDelete(tester);

      expectExpensePreserved();

      expect(item('expense-a'), findsNothing);

      expect(tester.takeException(), isNull);
    });

    testWidgets('blocks stale deletion after same account login', (
      tester,
    ) async {
      final container = await load(tester);

      await openDeleteDialog(tester);

      await changeSession(tester, container, null);
      await changeSession(tester, container, user);

      await confirmDelete(tester);

      expectExpensePreserved();

      expect(item('expense-a'), findsOneWidget);

      expect(tester.takeException(), isNull);
    });

    testWidgets('blocks deletion after switching to another user', (
      tester,
    ) async {
      final container = await load(tester);

      await openDeleteDialog(tester);

      await changeSession(tester, container, otherUser);

      await confirmDelete(tester);

      expectExpensePreserved();

      expect(item('expense-a'), findsNothing);
      expect(item('expense-b'), findsOneWidget);

      expect(tester.takeException(), isNull);
    });

    testWidgets('blocks stale deletion after switching back', (tester) async {
      final container = await load(tester);

      await openDeleteDialog(tester);

      await changeSession(tester, container, otherUser);

      await changeSession(tester, container, user);

      await confirmDelete(tester);

      expectExpensePreserved();

      expect(item('expense-a'), findsOneWidget);
      expect(item('expense-b'), findsNothing);

      expect(tester.takeException(), isNull);
    });

    testWidgets('allows fresh deletion after reauthentication', (tester) async {
      final container = await load(tester);

      await openDeleteDialog(tester);

      await changeSession(tester, container, null);
      await changeSession(tester, container, user);

      await confirmDelete(tester);

      expectExpensePreserved();

      await openDeleteDialog(tester);

      await confirmDelete(tester);

      expect(repository.deleteCalls, 1);
      expect(item('expense-a'), findsNothing);

      expect(find.text('Transação excluída com sucesso!'), findsOneWidget);

      expect(tester.takeException(), isNull);
    });

    testWidgets('invalidates edit form after logout and login', (tester) async {
      final container = await load(tester);

      await openMenu(tester, 'expense-a');

      await tap(tester, find.text('Editar').last);

      expect(find.byType(TransactionFormScreen), findsOneWidget);

      await changeSession(tester, container, null);
      await changeSession(tester, container, user);

      expect(find.text('Sua sessão foi alterada'), findsOneWidget);

      expect(find.text('Salvar alterações'), findsNothing);

      expect(repository.updateCalls, 0);

      await tap(tester, find.text('Voltar'));

      expect(item('expense-a'), findsOneWidget);
      expect(repository.updateCalls, 0);

      expect(find.text('Transação atualizada com sucesso!'), findsNothing);

      expect(tester.takeException(), isNull);
    });

    testWidgets('isolates transaction list when switching users', (
      tester,
    ) async {
      final container = await load(tester);

      expect(item('expense-a'), findsOneWidget);
      expect(item('income-a'), findsOneWidget);
      expect(item('expense-b'), findsNothing);

      await changeSession(tester, container, otherUser);

      expect(item('expense-a'), findsNothing);
      expect(item('income-a'), findsNothing);
      expect(item('expense-b'), findsOneWidget);

      await changeSession(tester, container, user);

      expect(item('expense-a'), findsOneWidget);
      expect(item('income-a'), findsOneWidget);
      expect(item('expense-b'), findsNothing);

      expect(tester.takeException(), isNull);
    });

    testWidgets('blocks opening form without authentication', (tester) async {
      await load(tester, authenticated: false);

      final button = find.widgetWithText(FilledButton, 'Nova transação');

      await tap(tester, button.first);

      expect(find.byType(TransactionFormScreen), findsNothing);

      expect(repository.createCalls, 0);
      expect(repository.updateCalls, 0);
      expect(repository.deleteCalls, 0);

      expect(tester.takeException(), isNull);
    });
  });
}
