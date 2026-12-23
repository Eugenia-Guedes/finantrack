import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:finantrack/features/auth/presentation/providers/auth_provider.dart';
import 'package:finantrack/features/categories/domain/models/financial_category.dart';
import 'package:finantrack/features/categories/presentation/providers/category_provider.dart';
import 'package:finantrack/features/categories/presentation/screens/categories_screen.dart';
import 'package:finantrack/features/categories/presentation/screens/category_form_screen.dart';
import 'package:finantrack/features/categories/presentation/widgets/category_list_item.dart';
import 'package:finantrack/features/categories/presentation/widgets/category_summary_cards.dart';
import 'package:finantrack/features/transactions/domain/models/transaction_type.dart';

import '../auth/fakes/fake_auth_repository.dart';
import 'fakes/fake_category_repository.dart';

void main() {
  late FakeAuthRepository auth;
  late FakeCategoryRepository repository;
  const salary = FinancialCategory(
    id: 'salary',
    userId: 'test-user-001',
    name: 'Salário',
    type: TransactionType.income,
    icon: 'wallet',
    color: '#10B981',
    isDefault: true,
  );
  const gym = FinancialCategory(
    id: 'gym',
    userId: 'test-user-001',
    name: 'Academia',
    type: TransactionType.expense,
    icon: 'fitness_center',
    color: '#8B5CF6',
  );
  const foreign = FinancialCategory(
    id: 'foreign',
    userId: 'test-user-002',
    name: 'Privada',
    type: TransactionType.expense,
    icon: 'category',
    color: '#059669',
  );
  final search = find.byKey(const ValueKey('category-search-field'));
  Finder item(String id) => find.byKey(ValueKey(id));
  Future<void> settle(WidgetTester t) async {
    await t.pump();
    await t.pump(const Duration(milliseconds: 100));
    await t.pumpAndSettle();
  }

  Future<void> load(
    WidgetTester t, {
    bool empty = false,
    bool authenticated = true,
    bool dark = false,
    Size size = const Size(1100, 900),
  }) async {
    auth = FakeAuthRepository();
    repository = FakeCategoryRepository();
    repository.seed(empty ? [] : [salary, gym, foreign]);
    if (authenticated) {
      await auth.signIn(email: 'teste@example.com', password: 'Password123!');
    }
    final container = ProviderContainer(
      overrides: [
        authRepositoryProvider.overrideWithValue(auth),
        categoryRepositoryProvider.overrideWithValue(repository),
      ],
    );
    t.view.devicePixelRatio = 1;
    t.view.physicalSize = size;
    addTearDown(t.view.resetPhysicalSize);
    addTearDown(t.view.resetDevicePixelRatio);
    addTearDown(() async {
      await t.pumpWidget(const SizedBox.shrink());
      container.dispose();
      await auth.dispose();
    });
    await t.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          theme: ThemeData(
            useMaterial3: true,
            brightness: dark ? Brightness.dark : Brightness.light,
          ),
          home: const Scaffold(body: CategoriesScreen()),
        ),
      ),
    );
    await settle(t);
  }

  Future<void> tap(WidgetTester t, Finder f) async {
    await t.ensureVisible(f);
    await t.pumpAndSettle();
    await t.tap(f);
    await settle(t);
  }

  Future<void> menu(WidgetTester t, String id) async {
    await tap(
      t,
      find.descendant(
        of: item(id),
        matching: find.byTooltip('Opções da categoria'),
      ),
    );
  }

  Future<void> save(WidgetTester t, String name) async {
    final field = find.byKey(const ValueKey('category-name-field'));
    await t.ensureVisible(field);
    await t.enterText(field, name);
    FocusManager.instance.primaryFocus?.unfocus();
    await settle(t);
    await tap(t, find.byKey(const ValueKey('save-category-button')));
  }

  testWidgets('shows heading and own categories only', (t) async {
    await load(t);
    expect(find.text('Minhas categorias'), findsOneWidget);
    expect(item('salary'), findsOneWidget);
    expect(item('gym'), findsOneWidget);
    expect(item('foreign'), findsNothing);
  });
  testWidgets('shows correct summary', (t) async {
    await load(t);
    final summary = t
        .widget<CategorySummaryCards>(find.byType(CategorySummaryCards))
        .summary;
    expect(summary.totalCount, 2);
    expect(summary.incomeCount, 1);
    expect(summary.expenseCount, 1);
    expect(summary.defaultCount, 1);
    expect(summary.customCount, 1);
  });
  testWidgets('searches by name', (t) async {
    await load(t);
    await t.enterText(search, 'ACADEMIA');
    await settle(t);
    expect(item('gym'), findsOneWidget);
    expect(item('salary'), findsNothing);
  });
  testWidgets('filters income', (t) async {
    await load(t);
    await tap(t, find.widgetWithText(ChoiceChip, 'Receitas'));
    expect(item('salary'), findsOneWidget);
    expect(item('gym'), findsNothing);
  });
  testWidgets('filters expenses and clears filters', (t) async {
    await load(t);
    await tap(t, find.widgetWithText(ChoiceChip, 'Despesas'));
    expect(item('gym'), findsOneWidget);
    expect(item('salary'), findsNothing);
    await tap(t, find.text('Limpar filtros'));
    expect(find.byType(CategoryListItem), findsNWidgets(2));
  });
  testWidgets('shows no search results', (t) async {
    await load(t);
    await t.enterText(search, 'inexistente');
    await settle(t);
    expect(find.text('Nenhuma categoria encontrada'), findsOneWidget);
  });
  testWidgets('shows empty state', (t) async {
    await load(t, empty: true);
    expect(find.text('Nenhuma categoria cadastrada'), findsOneWidget);
  });
  testWidgets('refreshes categories', (t) async {
    await load(t);
    final before = repository.getCalls;
    await tap(t, find.byTooltip('Atualizar categorias'));
    expect(repository.getCalls, greaterThan(before));
    expect(item('gym'), findsOneWidget);
  });
  testWidgets('creates category and refreshes list', (t) async {
    await load(t);
    await tap(t, find.byKey(const ValueKey('new-category-button')));
    expect(find.byType(CategoryFormScreen), findsOneWidget);
    await save(t, 'Livros');
    expect(repository.createCalls, 1);
    expect(find.text('Livros'), findsOneWidget);
    expect(find.text('Categoria cadastrada com sucesso!'), findsOneWidget);
  });
  testWidgets('edits category and refreshes list', (t) async {
    await load(t);
    await menu(t, 'gym');
    await tap(t, find.text('Editar'));
    await save(t, 'Esportes');
    expect(repository.updateCalls, 1);
    expect(find.text('Esportes'), findsOneWidget);
    expect(find.text('Academia'), findsNothing);
  });
  testWidgets('cancels deletion', (t) async {
    await load(t);
    await menu(t, 'gym');
    await tap(t, find.text('Excluir'));
    await tap(t, find.text('Cancelar'));
    expect(repository.deleteCalls, 0);
    expect(item('gym'), findsOneWidget);
  });
  testWidgets('confirms deletion and refreshes list', (t) async {
    await load(t);
    await menu(t, 'gym');
    await tap(t, find.text('Excluir'));
    await tap(t, find.byKey(const ValueKey('confirm-delete-category-button')));
    expect(repository.deleteCalls, 1);
    expect(item('gym'), findsNothing);
  });
  testWidgets('default category has no delete action', (t) async {
    await load(t);
    await menu(t, 'salary');
    expect(find.text('Editar'), findsOneWidget);
    expect(find.text('Excluir'), findsNothing);
  });
  testWidgets('linked category cannot be deleted', (t) async {
    await load(t);
    repository.markCategoryAsLinked('gym');
    await menu(t, 'gym');
    await tap(t, find.text('Excluir'));
    await tap(t, find.byKey(const ValueKey('confirm-delete-category-button')));
    expect(repository.deleteCalls, 1);
    expect(item('gym'), findsOneWidget);
    expect(
      find.textContaining('Esta categoria está vinculada'),
      findsOneWidget,
    );
  });
  testWidgets('blocks unauthenticated access', (t) async {
    await load(t, authenticated: false);
    expect(find.text('Entre na sua conta para continuar.'), findsOneWidget);
    expect(find.byType(CategoryListItem), findsNothing);
  });
  testWidgets('hides categories after logout', (t) async {
    await load(t);
    await auth.signOut();
    await settle(t);
    expect(find.byType(CategoryListItem), findsNothing);
    expect(find.text('Entre na sua conta para continuar.'), findsOneWidget);
  });
  testWidgets('supports narrow dark layout', (t) async {
    await load(t, dark: true, size: const Size(320, 568));
    await t.ensureVisible(item('gym'));
    await settle(t);
    expect(t.takeException(), isNull);
  });

  group('session protection regressions', () {
    final confirmDelete = find.byKey(
      const ValueKey('confirm-delete-category-button'),
    );

    Future<void> openDeleteDialog(WidgetTester t) async {
      await menu(t, 'gym');
      await tap(t, find.text('Excluir'));

      expect(confirmDelete, findsOneWidget);
    }

    Future<void> signInAgain(WidgetTester t) async {
      await auth.signIn(email: 'teste@example.com', password: 'Password123!');

      await settle(t);
    }

    testWidgets('blocks deletion after logout with dialog open', (t) async {
      await load(t);
      await openDeleteDialog(t);

      await auth.signOut();
      await settle(t);

      await tap(t, confirmDelete);

      expect(repository.deleteCalls, 0);
      expect(repository.categories.any((c) => c.id == 'gym'), isTrue);

      expect(find.text('Categoria excluída com sucesso!'), findsNothing);

      expect(t.takeException(), isNull);
    });

    testWidgets('blocks stale deletion after signing into same account', (
      t,
    ) async {
      await load(t);
      await openDeleteDialog(t);

      await auth.signOut();
      await settle(t);

      await signInAgain(t);

      await tap(t, confirmDelete);

      expect(repository.deleteCalls, 0);
      expect(item('gym'), findsOneWidget);

      expect(find.text('Categoria excluída com sucesso!'), findsNothing);

      expect(t.takeException(), isNull);
    });

    testWidgets('blocks stale deletion after multiple session changes', (
      t,
    ) async {
      await load(t);
      await openDeleteDialog(t);

      for (var i = 0; i < 2; i++) {
        await auth.signOut();
        await settle(t);

        await signInAgain(t);
      }

      await tap(t, confirmDelete);

      expect(repository.deleteCalls, 0);
      expect(item('gym'), findsOneWidget);
      expect(t.takeException(), isNull);
    });

    testWidgets('allows fresh deletion after session is restored', (t) async {
      await load(t);
      await openDeleteDialog(t);

      await auth.signOut();
      await settle(t);

      await signInAgain(t);

      await tap(t, confirmDelete);

      expect(repository.deleteCalls, 0);
      expect(item('gym'), findsOneWidget);

      await openDeleteDialog(t);
      await tap(t, confirmDelete);

      expect(repository.deleteCalls, 1);
      expect(item('gym'), findsNothing);

      expect(find.text('Categoria excluída com sucesso!'), findsOneWidget);

      expect(t.takeException(), isNull);
    });

    testWidgets('invalidates edit form after logout and same account login', (
      t,
    ) async {
      await load(t);

      await menu(t, 'gym');
      await tap(t, find.text('Editar'));

      expect(find.byType(CategoryFormScreen), findsOneWidget);

      await auth.signOut();
      await settle(t);

      await signInAgain(t);

      expect(find.text('Sua sessão foi alterada'), findsOneWidget);

      expect(find.byKey(const ValueKey('save-category-button')), findsNothing);

      expect(repository.updateCalls, 0);

      await tap(t, find.text('Voltar'));

      expect(item('gym'), findsOneWidget);
      expect(repository.updateCalls, 0);

      expect(find.text('Categoria atualizada com sucesso!'), findsNothing);

      expect(t.takeException(), isNull);
    });
  });
}
