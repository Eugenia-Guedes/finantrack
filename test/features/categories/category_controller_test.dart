import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:finantrack/features/auth/presentation/providers/auth_provider.dart';
import 'package:finantrack/features/categories/domain/exceptions/category_exception.dart';
import 'package:finantrack/features/categories/domain/models/category_input.dart';
import 'package:finantrack/features/categories/domain/models/financial_category.dart';
import 'package:finantrack/features/categories/presentation/providers/category_controller.dart';
import 'package:finantrack/features/categories/presentation/providers/category_provider.dart';
import 'package:finantrack/features/transactions/domain/models/transaction_type.dart';

import '../auth/fakes/fake_auth_repository.dart';
import 'fakes/fake_category_repository.dart';

void main() {
  late ProviderContainer container;
  late FakeAuthRepository authRepository;
  late FakeCategoryRepository categoryRepository;
  late CategoryController controller;

  const userId = 'test-user-001';

  const customCategory = FinancialCategory(
    id: 'category-001',
    userId: userId,
    name: 'Academia',
    type: TransactionType.expense,
    icon: 'fitness_center',
    color: '#059669',
  );

  const defaultCategory = FinancialCategory(
    id: 'category-002',
    userId: userId,
    name: 'Alimentação',
    type: TransactionType.expense,
    icon: 'restaurant',
    color: '#3B82F6',
    isDefault: true,
  );

  const incomeCategory = FinancialCategory(
    id: 'category-003',
    userId: userId,
    name: 'Salário',
    type: TransactionType.income,
    icon: 'wallet',
    color: '#10B981',
    isDefault: true,
  );

  const otherUserCategory = FinancialCategory(
    id: 'category-004',
    userId: 'test-user-002',
    name: 'Transporte',
    type: TransactionType.expense,
    icon: 'directions_car',
    color: '#F59E0B',
  );

  const validInput = CategoryInput(
    name: 'Viagens',
    type: TransactionType.expense,
    icon: 'flight',
    color: '#14B8A6',
  );

  const invalidInput = CategoryInput(
    name: '',
    type: TransactionType.expense,
    icon: 'category',
    color: '#059669',
  );

  const incomeInput = CategoryInput(
    name: 'Consultoria',
    type: TransactionType.income,
    icon: 'work',
    color: '#10B981',
  );

  AsyncValue<void> operationState() {
    return container.read(categoryControllerProvider);
  }

  void expectError(String message) {
    final state = operationState();

    expect(state.hasError, isTrue);
    expect(state.error, message);
  }

  Future<void> signOut() async {
    await authRepository.signOut();

    await container.pump();

    categoryRepository.userId = null;

    expect(container.read(currentUserProvider), isNull);
  }

  setUp(() async {
    authRepository = FakeAuthRepository();

    categoryRepository = FakeCategoryRepository();

    categoryRepository.seed([
      customCategory,
      defaultCategory,
      incomeCategory,
      otherUserCategory,
    ]);

    await authRepository.signIn(
      email: 'teste@example.com',
      password: 'Password123!',
    );

    container = ProviderContainer(
      overrides: [
        authRepositoryProvider.overrideWithValue(authRepository),
        categoryRepositoryProvider.overrideWithValue(categoryRepository),
      ],
    );

    container.listen(authStateProvider, (_, _) {}, fireImmediately: true);

    await container.read(authStateProvider.future);

    container.listen(
      categoryControllerProvider,
      (_, _) {},
      fireImmediately: true,
    );

    container.listen(categoriesProvider, (_, _) {}, fireImmediately: true);

    await container.read(categoriesProvider.future);

    controller = container.read(categoryControllerProvider.notifier);
  });

  tearDown(() async {
    container.dispose();
    await authRepository.dispose();
  });

  group('CategoryController - Initial state', () {
    test('starts without loading or error', () {
      expect(operationState().hasValue, isTrue);
      expect(operationState().isLoading, isFalse);
      expect(operationState().hasError, isFalse);
    });

    test('loads only authenticated user categories', () async {
      final categories = await container.read(categoriesProvider.future);

      expect(categories, hasLength(3));

      expect(categories.every((category) => category.userId == userId), isTrue);
    });
  });

  group('CategoryController - Creation', () {
    test('creates a valid expense category', () async {
      final result = await controller.createCategory(validInput);

      expect(result, isTrue);
      expect(categoryRepository.createCalls, 1);
      expect(operationState().hasValue, isTrue);

      expect(
        categoryRepository.categories.any(
          (category) => category.name == 'Viagens',
        ),
        isTrue,
      );
    });

    test('creates a valid income category', () async {
      final result = await controller.createCategory(incomeInput);

      expect(result, isTrue);

      final category = categoryRepository.categories.firstWhere(
        (category) => category.name == 'Consultoria',
      );

      expect(category.isIncome, isTrue);
    });

    test('rejects invalid input before repository call', () async {
      final result = await controller.createCategory(invalidInput);

      expect(result, isFalse);
      expect(categoryRepository.createCalls, 0);

      expectError('Informe o nome da categoria.');
    });

    test('maps duplicate category error', () async {
      final result = await controller.createCategory(
        CategoryInput.fromCategory(customCategory),
      );

      expect(result, isFalse);

      expectError('Já existe uma categoria com esse nome e tipo.');
    });

    test('maps unexpected repository failure', () async {
      categoryRepository.shouldFail = true;

      final result = await controller.createCategory(validInput);

      expect(result, isFalse);

      expectError('Ocorreu um erro inesperado. Tente novamente.');
    });

    test('refreshes categories after creation', () async {
      final result = await controller.createCategory(validInput);

      expect(result, isTrue);

      final categories = await container.read(categoriesProvider.future);

      expect(categories, hasLength(4));

      expect(categories.any((category) => category.name == 'Viagens'), isTrue);
    });
  });

  group('CategoryController - Updates', () {
    test('updates an existing category', () async {
      final result = await controller.updateCategory(
        customCategory.id,
        validInput,
      );

      expect(result, isTrue);
      expect(categoryRepository.updateCalls, 1);

      final category = await categoryRepository.getCategoryById(
        customCategory.id,
      );

      expect(category?.name, 'Viagens');
      expect(category?.icon, 'flight');
      expect(category?.color, '#14B8A6');
    });

    test('rejects invalid update input', () async {
      final result = await controller.updateCategory(
        customCategory.id,
        invalidInput,
      );

      expect(result, isFalse);
      expect(categoryRepository.updateCalls, 0);

      expectError('Informe o nome da categoria.');
    });

    test('rejects empty category id', () async {
      final result = await controller.updateCategory(' ', validInput);

      expect(result, isFalse);
      expect(categoryRepository.updateCalls, 0);

      expectError('A categoria não foi encontrada.');
    });

    test('rejects category type changes', () async {
      final result = await controller.updateCategory(
        customCategory.id,
        incomeInput,
      );

      expect(result, isFalse);

      expectError('Não é possível alterar o tipo da categoria.');
    });

    test('rejects update of another user category', () async {
      final result = await controller.updateCategory(
        otherUserCategory.id,
        validInput,
      );

      expect(result, isFalse);

      expectError('A categoria não foi encontrada.');
    });

    test('allows editing default category', () async {
      final result = await controller.updateCategory(
        defaultCategory.id,
        validInput,
      );

      expect(result, isTrue);

      final category = await categoryRepository.getCategoryById(
        defaultCategory.id,
      );

      expect(category?.isDefault, isTrue);
      expect(category?.name, 'Viagens');
    });

    test('refreshes categories after update', () async {
      await controller.updateCategory(customCategory.id, validInput);

      final categories = await container.read(categoriesProvider.future);

      final updated = categories.firstWhere(
        (category) => category.id == customCategory.id,
      );

      expect(updated.name, 'Viagens');
      expect(updated.color, '#14B8A6');
    });
  });

  group('CategoryController - Deletion', () {
    test('deletes custom category', () async {
      final result = await controller.deleteCategory(customCategory.id);

      expect(result, isTrue);
      expect(categoryRepository.deleteCalls, 1);

      expect(
        await categoryRepository.getCategoryById(customCategory.id),
        isNull,
      );
    });

    test('protects default category', () async {
      final result = await controller.deleteCategory(defaultCategory.id);

      expect(result, isFalse);

      expectError('Categorias padrão não podem ser excluídas.');
    });

    test('protects linked category', () async {
      categoryRepository.markCategoryAsLinked(customCategory.id);

      final result = await controller.deleteCategory(customCategory.id);

      expect(result, isFalse);

      expectError(
        'Esta categoria está vinculada a transações, '
        'orçamentos ou recorrências e não pode ser excluída.',
      );
    });

    test('rejects empty id before repository call', () async {
      final result = await controller.deleteCategory('');

      expect(result, isFalse);
      expect(categoryRepository.deleteCalls, 0);

      expectError('A categoria não foi encontrada.');
    });

    test('rejects deletion of another user category', () async {
      final result = await controller.deleteCategory(otherUserCategory.id);

      expect(result, isFalse);

      expectError('A categoria não foi encontrada.');
    });

    test('refreshes categories after deletion', () async {
      await controller.deleteCategory(customCategory.id);

      final categories = await container.read(categoriesProvider.future);

      expect(categories, hasLength(2));

      expect(
        categories.any((category) => category.id == customCategory.id),
        isFalse,
      );
    });
  });

  group('CategoryController - Operation state', () {
    test('exposes loading state during operation', () async {
      categoryRepository.operationDelay = const Duration(milliseconds: 30);

      final operation = controller.createCategory(validInput);

      expect(operationState().isLoading, isTrue);

      expect(await operation, isTrue);

      expect(operationState().isLoading, isFalse);
      expect(operationState().hasValue, isTrue);
    });

    test('prevents simultaneous create operations', () async {
      categoryRepository.operationDelay = const Duration(milliseconds: 30);

      final first = controller.createCategory(validInput);

      final second = await controller.createCategory(incomeInput);

      expect(second, isFalse);
      expect(await first, isTrue);
      expect(categoryRepository.createCalls, 1);
    });

    test('prevents deletion while creating', () async {
      categoryRepository.operationDelay = const Duration(milliseconds: 30);

      final creation = controller.createCategory(validInput);

      final deletion = await controller.deleteCategory(customCategory.id);

      expect(deletion, isFalse);
      expect(categoryRepository.deleteCalls, 0);
      expect(await creation, isTrue);
    });

    test('clears previous error', () async {
      await controller.createCategory(invalidInput);

      expect(operationState().hasError, isTrue);

      controller.clearError();

      expect(operationState().hasError, isFalse);
      expect(operationState().hasValue, isTrue);
    });

    test('does not clear loading state', () async {
      categoryRepository.operationDelay = const Duration(milliseconds: 30);

      final operation = controller.createCategory(validInput);

      controller.clearError();

      expect(operationState().isLoading, isTrue);
      expect(await operation, isTrue);
    });

    test('allows retry after failure', () async {
      categoryRepository.shouldFail = true;

      expect(await controller.createCategory(validInput), isFalse);

      categoryRepository.shouldFail = false;

      expect(await controller.createCategory(validInput), isTrue);

      expect(operationState().hasError, isFalse);
    });

    test('does not refresh categories after failed operation', () async {
      final previousCalls = categoryRepository.getCalls;

      await controller.createCategory(invalidInput);

      await container.pump();

      expect(categoryRepository.getCalls, previousCalls);
    });

    test('maps specific repository exception', () async {
      categoryRepository.operationError = const CategoryException(
        CategoryErrorCode.sessionChanged,
        'Session changed',
      );

      final result = await controller.createCategory(validInput);

      expect(result, isFalse);

      expectError('Sua sessão foi alterada. Tente novamente.');
    });
  });

  group('CategoryController - Session security', () {
    test('rejects creation without authenticated user', () async {
      await signOut();

      final result = await controller.createCategory(validInput);

      expect(result, isFalse);
      expect(categoryRepository.createCalls, 0);

      expectError('Entre na sua conta para continuar.');
    });

    test('rejects update without authenticated user', () async {
      await signOut();

      final result = await controller.updateCategory(
        customCategory.id,
        validInput,
      );

      expect(result, isFalse);
      expect(categoryRepository.updateCalls, 0);

      expectError('Entre na sua conta para continuar.');
    });

    test('rejects deletion without authenticated user', () async {
      await signOut();

      final result = await controller.deleteCategory(customCategory.id);

      expect(result, isFalse);
      expect(categoryRepository.deleteCalls, 0);

      expectError('Entre na sua conta para continuar.');
    });

    test('resets operation error after logout', () async {
      await controller.createCategory(invalidInput);

      expect(operationState().hasError, isTrue);

      await signOut();

      expect(operationState().hasError, isFalse);
      expect(operationState().isLoading, isFalse);
    });

    test('ignores delayed creation after logout', () async {
      categoryRepository.operationDelay = const Duration(milliseconds: 50);

      final operation = controller.createCategory(validInput);

      await signOut();

      expect(await operation, isFalse);

      expect(operationState().hasError, isFalse);
      expect(operationState().isLoading, isFalse);

      expect(
        categoryRepository.categories.any(
          (category) => category.name == 'Viagens',
        ),
        isFalse,
      );
    });

    test('ignores delayed update after logout', () async {
      categoryRepository.operationDelay = const Duration(milliseconds: 50);

      final operation = controller.updateCategory(
        customCategory.id,
        validInput,
      );

      await signOut();

      expect(await operation, isFalse);
      expect(operationState().hasError, isFalse);

      expect(categoryRepository.categories, contains(customCategory));
    });

    test('ignores delayed deletion after logout', () async {
      categoryRepository.operationDelay = const Duration(milliseconds: 50);

      final operation = controller.deleteCategory(customCategory.id);

      await signOut();

      expect(await operation, isFalse);
      expect(operationState().hasError, isFalse);

      expect(categoryRepository.categories, contains(customCategory));
    });

    test('hides categories after logout', () async {
      await signOut();

      final categories = container.read(visibleCategoriesProvider);

      expect(categories.asData?.value, isEmpty);
    });
  });
}
