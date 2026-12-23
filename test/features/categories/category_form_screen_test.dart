import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:finantrack/features/auth/presentation/providers/auth_provider.dart';
import 'package:finantrack/features/categories/domain/models/financial_category.dart';
import 'package:finantrack/features/categories/presentation/providers/category_provider.dart';
import 'package:finantrack/features/categories/presentation/screens/category_form_screen.dart';
import 'package:finantrack/features/categories/presentation/widgets/category_avatar.dart';
import 'package:finantrack/features/transactions/domain/models/transaction_type.dart';

import '../auth/fakes/fake_auth_repository.dart';
import 'fakes/fake_category_repository.dart';

void main() {
  late FakeAuthRepository authRepository;
  late FakeCategoryRepository repository;
  late ProviderContainer container;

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

  const foreignCategory = FinancialCategory(
    id: 'foreign-001',
    userId: 'test-user-002',
    name: 'Categoria privada',
    type: TransactionType.expense,
    icon: 'category',
    color: '#059669',
  );

  final nameField = find.byKey(const ValueKey('category-name-field'));

  final saveButton = find.byKey(const ValueKey('save-category-button'));

  Future<void> initializeDependencies() async {
    authRepository = FakeAuthRepository();
    repository = FakeCategoryRepository();
    repository.seed([customCategory, defaultCategory, foreignCategory]);

    await authRepository.signIn(
      email: 'teste@example.com',
      password: 'Password123!',
    );

    container = ProviderContainer(
      overrides: [
        authRepositoryProvider.overrideWithValue(authRepository),
        categoryRepositoryProvider.overrideWithValue(repository),
      ],
    );

    container.listen(authStateProvider, (_, _) {}, fireImmediately: true);
    await container.read(authStateProvider.future);
  }

  Future<void> loadForm(
    WidgetTester tester, {
    FinancialCategory? category,
    ValueChanged<bool?>? onResult,
    double width = 1000,
    double height = 900,
    bool dark = false,
  }) async {
    await initializeDependencies();

    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = Size(width, height);

    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    addTearDown(() async {
      await tester.pumpWidget(const SizedBox.shrink());

      container.dispose();
      await authRepository.dispose();
    });

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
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
                      final result = await Navigator.of(context).push<bool>(
                        MaterialPageRoute(
                          builder: (_) =>
                              CategoryFormScreen(category: category),
                        ),
                      );

                      onResult?.call(result);
                    },
                    child: const Text('Abrir formulário'),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Abrir formulário'));
    await tester.pumpAndSettle();
  }

  Future<void> tapVisible(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Future<void> enterName(WidgetTester tester, String name) async {
    await tester.ensureVisible(nameField);
    await tester.enterText(nameField, name);
    await tester.pumpAndSettle();
  }

  Future<void> save(WidgetTester tester) async {
    FocusManager.instance.primaryFocus?.unfocus();

    await tester.pumpAndSettle();
    await tapVisible(tester, saveButton);
  }

  group('CategoryFormScreen creation', () {
    testWidgets('displays creation title', (tester) async {
      await loadForm(tester);

      expect(find.text('Nova categoria'), findsOneWidget);
    });

    testWidgets('starts with empty name', (tester) async {
      await loadForm(tester);

      final field = tester.widget<TextFormField>(nameField);

      expect(field.controller?.text, isEmpty);
    });

    testWidgets('starts with expense type', (tester) async {
      await loadForm(tester);

      final chip = tester.widget<ChoiceChip>(
        find.widgetWithText(ChoiceChip, 'Despesa'),
      );

      expect(chip.selected, isTrue);
    });

    testWidgets('allows income type selection', (tester) async {
      await loadForm(tester);

      final finder = find.widgetWithText(ChoiceChip, 'Receita');

      await tapVisible(tester, finder);

      expect(tester.widget<ChoiceChip>(finder).selected, isTrue);
    });

    testWidgets('updates preview name', (tester) async {
      await loadForm(tester);

      await enterName(tester, 'Investimentos extras');

      expect(find.text('Investimentos extras'), findsWidgets);
    });

    testWidgets('updates preview icon', (tester) async {
      await loadForm(tester);

      await tapVisible(
        tester,
        find.byKey(const ValueKey('category-icon-wallet')),
      );

      final avatar = tester.widget<CategoryAvatar>(find.byType(CategoryAvatar));

      expect(avatar.icon, 'wallet');
    });

    testWidgets('updates preview color', (tester) async {
      await loadForm(tester);

      await tapVisible(
        tester,
        find.byKey(const ValueKey('category-color-#8B5CF6')),
      );

      final avatar = tester.widget<CategoryAvatar>(find.byType(CategoryAvatar));

      expect(avatar.color, '#8B5CF6');
    });

    testWidgets('rejects empty name', (tester) async {
      await loadForm(tester);

      await save(tester);

      expect(repository.createCalls, 0);

      await tester.ensureVisible(nameField);
      await tester.pumpAndSettle();

      expect(find.text('Informe o nome da categoria.'), findsOneWidget);
    });

    testWidgets('creates category successfully', (tester) async {
      bool? result;

      await loadForm(tester, onResult: (value) => result = value);

      await enterName(tester, 'Livros');
      await save(tester);

      expect(repository.createCalls, 1);

      final created = repository.categories.firstWhere(
        (category) => category.name == 'Livros',
      );

      expect(created.type, TransactionType.expense);
      expect(created.isDefault, isFalse);
      expect(result, isTrue);
    });

    testWidgets('creates income category', (tester) async {
      await loadForm(tester);

      await tapVisible(tester, find.widgetWithText(ChoiceChip, 'Receita'));

      await enterName(tester, 'Renda extra');
      await save(tester);

      final created = repository.categories.firstWhere(
        (category) => category.name == 'Renda extra',
      );

      expect(created.type, TransactionType.income);
    });

    testWidgets('rejects duplicate category name', (tester) async {
      await loadForm(tester);

      await enterName(tester, 'academia');
      await save(tester);

      expect(repository.createCalls, 1);

      expect(
        find.text('Já existe uma categoria com esse nome e tipo.'),
        findsOneWidget,
      );

      expect(find.byType(CategoryFormScreen), findsOneWidget);
    });

    testWidgets('cancels without creating category', (tester) async {
      bool? result;

      await loadForm(tester, onResult: (value) => result = value);

      await enterName(tester, 'Livros');

      await tapVisible(tester, find.text('Cancelar'));

      expect(repository.createCalls, 0);
      expect(result, isFalse);
    });
  });

  group('CategoryFormScreen editing', () {
    testWidgets('displays editing title', (tester) async {
      await loadForm(tester, category: customCategory);

      expect(find.text('Editar categoria'), findsOneWidget);
    });

    testWidgets('loads existing category name', (tester) async {
      await loadForm(tester, category: customCategory);

      final field = tester.widget<TextFormField>(nameField);

      expect(field.controller?.text, 'Academia');
    });

    testWidgets('loads existing icon and color', (tester) async {
      await loadForm(tester, category: customCategory);

      final avatar = tester.widget<CategoryAvatar>(find.byType(CategoryAvatar));

      expect(avatar.icon, 'fitness_center');
      expect(avatar.color, '#8B5CF6');
    });

    testWidgets('prevents type change during editing', (tester) async {
      await loadForm(tester, category: customCategory);

      final incomeChip = tester.widget<ChoiceChip>(
        find.widgetWithText(ChoiceChip, 'Receita'),
      );

      final expenseChip = tester.widget<ChoiceChip>(
        find.widgetWithText(ChoiceChip, 'Despesa'),
      );

      expect(incomeChip.onSelected, isNull);
      expect(expenseChip.onSelected, isNull);
      expect(expenseChip.selected, isTrue);
    });

    testWidgets('updates existing category', (tester) async {
      bool? result;

      await loadForm(
        tester,
        category: customCategory,
        onResult: (value) => result = value,
      );

      await enterName(tester, 'Academia e esportes');
      await save(tester);

      final updated = repository.categories.firstWhere(
        (category) => category.id == customCategory.id,
      );

      expect(repository.updateCalls, 1);
      expect(repository.createCalls, 0);
      expect(updated.name, 'Academia e esportes');
      expect(updated.type, TransactionType.expense);
      expect(result, isTrue);
    });

    testWidgets('displays default category protection', (tester) async {
      await loadForm(tester, category: defaultCategory);

      expect(
        find.textContaining('Esta é uma categoria padrão.'),
        findsOneWidget,
      );
    });

    testWidgets('allows default category customization', (tester) async {
      await loadForm(tester, category: defaultCategory);

      await enterName(tester, 'Salário mensal');
      await save(tester);

      final updated = repository.categories.firstWhere(
        (category) => category.id == defaultCategory.id,
      );

      expect(updated.name, 'Salário mensal');
      expect(updated.isDefault, isTrue);
      expect(updated.type, TransactionType.income);
    });
  });

  group('CategoryFormScreen session protection', () {
    testWidgets('blocks editing another user category', (tester) async {
      await loadForm(tester, category: foreignCategory);

      expect(find.text('Sua sessão foi alterada'), findsOneWidget);

      expect(nameField, findsNothing);
      expect(saveButton, findsNothing);
      expect(repository.updateCalls, 0);
    });

    testWidgets('invalidates form after logout', (tester) async {
      await loadForm(tester);

      expect(container.read(currentUserProvider)?.id, 'test-user-001');

      await authRepository.signOut();

      expect(authRepository.currentUser, isNull);

      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      await tester.pumpAndSettle();

      expect(container.read(authStateProvider).asData?.value, isNull);

      expect(container.read(currentUserProvider), isNull);

      expect(find.text('Sua sessão foi alterada'), findsOneWidget);

      expect(saveButton, findsNothing);
      expect(nameField, findsNothing);
      expect(repository.createCalls, 0);
      expect(repository.updateCalls, 0);
    });

    testWidgets('does not reactivate invalidated form', (tester) async {
      await loadForm(tester);

      await authRepository.signOut();

      expect(authRepository.currentUser, isNull);

      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      await tester.pumpAndSettle();

      expect(container.read(currentUserProvider), isNull);

      expect(find.text('Sua sessão foi alterada'), findsOneWidget);

      await authRepository.signIn(
        email: 'teste@example.com',
        password: 'Password123!',
      );

      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      await tester.pumpAndSettle();

      expect(container.read(currentUserProvider)?.id, 'test-user-001');

      expect(find.text('Sua sessão foi alterada'), findsOneWidget);

      expect(saveButton, findsNothing);
      expect(nameField, findsNothing);
      expect(repository.createCalls, 0);
      expect(repository.updateCalls, 0);
    });
  });

  group('CategoryFormScreen layout', () {
    testWidgets('supports narrow mobile screen', (tester) async {
      await loadForm(tester, width: 320, height: 568);

      await tester.ensureVisible(saveButton);
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
    });

    testWidgets('supports dark theme', (tester) async {
      await loadForm(tester, dark: true);

      expect(find.byType(CategoryFormScreen), findsOneWidget);

      expect(tester.takeException(), isNull);
    });

    testWidgets('supports mobile editing layout', (tester) async {
      await loadForm(
        tester,
        category: defaultCategory,
        width: 320,
        height: 568,
        dark: true,
      );

      await tester.ensureVisible(saveButton);
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
    });
  });
}
