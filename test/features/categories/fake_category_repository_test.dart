import 'package:flutter_test/flutter_test.dart';

import 'package:finantrack/features/categories/domain/exceptions/category_exception.dart';
import 'package:finantrack/features/categories/domain/models/category_input.dart';
import 'package:finantrack/features/categories/domain/models/financial_category.dart';
import 'package:finantrack/features/transactions/domain/models/transaction_type.dart';

import 'fakes/fake_category_repository.dart';

void main() {
  late FakeCategoryRepository repository;

  const user1 = 'test-user-001';
  const user2 = 'test-user-002';

  const defaultCategory = FinancialCategory(
    id: 'category-001',
    userId: user1,
    name: 'Alimentação',
    type: TransactionType.expense,
    icon: 'restaurant',
    color: '#3B82F6',
    isDefault: true,
  );

  const customCategory = FinancialCategory(
    id: 'category-002',
    userId: user1,
    name: 'Academia',
    type: TransactionType.expense,
    icon: 'fitness_center',
    color: '#059669',
  );

  const incomeCategory = FinancialCategory(
    id: 'category-003',
    userId: user1,
    name: 'Salário',
    type: TransactionType.income,
    icon: 'wallet',
    color: '#10B981',
    isDefault: true,
  );

  const otherUserCategory = FinancialCategory(
    id: 'category-004',
    userId: user2,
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

  Matcher categoryError(CategoryErrorCode code) {
    return isA<CategoryException>().having((error) => error.code, 'code', code);
  }

  setUp(() {
    repository = FakeCategoryRepository();

    repository.seed([
      defaultCategory,
      customCategory,
      incomeCategory,
      otherUserCategory,
    ]);
  });

  group('FakeCategoryRepository - Queries', () {
    test('returns only current user categories', () async {
      final result = await repository.getCategories();

      expect(result, hasLength(3));
      expect(result.every((category) => category.userId == user1), isTrue);
    });

    test('sorts categories by name', () async {
      final result = await repository.getCategories();

      expect(result.map((category) => category.name), [
        'Academia',
        'Alimentação',
        'Salário',
      ]);
    });

    test('filters expense categories', () async {
      final result = await repository.getCategories(
        type: TransactionType.expense,
      );

      expect(result, hasLength(2));
      expect(result.every((category) => category.isExpense), isTrue);
    });

    test('filters income categories', () async {
      final result = await repository.getCategories(
        type: TransactionType.income,
      );

      expect(result, [incomeCategory]);
    });

    test('finds category by id', () async {
      final result = await repository.getCategoryById(customCategory.id);

      expect(result, customCategory);
    });

    test('returns null for unknown category', () async {
      final result = await repository.getCategoryById('unknown-id');

      expect(result, isNull);
    });

    test('does not return another user category', () async {
      final result = await repository.getCategoryById(otherUserCategory.id);

      expect(result, isNull);
    });

    test('returns correct categories after user switch', () async {
      repository.userId = user2;

      final result = await repository.getCategories();

      expect(result, [otherUserCategory]);
    });

    test('returns an immutable list', () async {
      final result = await repository.getCategories();

      expect(() => result.clear(), throwsUnsupportedError);
    });

    test('tracks query counters', () async {
      await repository.getCategories();
      await repository.getCategories();
      await repository.getCategoryById(customCategory.id);

      expect(repository.getCalls, 2);
      expect(repository.getByIdCalls, 1);
    });
  });

  group('FakeCategoryRepository - Creation', () {
    test('creates a custom category', () async {
      final result = await repository.createCategory(validInput);

      expect(result.name, 'Viagens');
      expect(result.userId, user1);
      expect(result.type, TransactionType.expense);
      expect(result.isDefault, isFalse);
      expect(repository.categories, hasLength(5));
    });

    test('generates unique ids', () async {
      final first = await repository.createCategory(validInput);

      final second = await repository.createCategory(
        const CategoryInput(
          name: 'Farmácia',
          type: TransactionType.expense,
          icon: 'favorite',
          color: '#EF4444',
        ),
      );

      expect(first.id, isNot(second.id));
    });

    test('normalizes input values', () async {
      final result = await repository.createCategory(
        const CategoryInput(
          name: '  Viagens  ',
          type: TransactionType.expense,
          icon: '  flight  ',
          color: '  #14b8a6  ',
        ),
      );

      expect(result.name, 'Viagens');
      expect(result.icon, 'flight');
      expect(result.color, '#14B8A6');
    });

    test('rejects duplicate name', () async {
      await expectLater(
        repository.createCategory(CategoryInput.fromCategory(customCategory)),
        throwsA(categoryError(CategoryErrorCode.duplicateName)),
      );
    });

    test('rejects case insensitive duplicate', () async {
      await expectLater(
        repository.createCategory(
          const CategoryInput(
            name: '  ACADEMIA  ',
            type: TransactionType.expense,
            icon: 'fitness_center',
            color: '#059669',
          ),
        ),
        throwsA(categoryError(CategoryErrorCode.duplicateName)),
      );
    });

    test('allows same name with different type', () async {
      final result = await repository.createCategory(
        const CategoryInput(
          name: 'Academia',
          type: TransactionType.income,
          icon: 'wallet',
          color: '#059669',
        ),
      );

      expect(result.isIncome, isTrue);
    });

    test('allows same name owned by another user', () async {
      final result = await repository.createCategory(
        CategoryInput.fromCategory(otherUserCategory),
      );

      expect(result.name, 'Transporte');
      expect(result.userId, user1);
    });

    test('rejects invalid input', () async {
      await expectLater(
        repository.createCategory(
          const CategoryInput(
            name: '',
            type: TransactionType.expense,
            icon: 'category',
            color: '#059669',
          ),
        ),
        throwsA(categoryError(CategoryErrorCode.invalidInput)),
      );
    });
  });

  group('FakeCategoryRepository - Updates', () {
    test('updates name icon and color', () async {
      final result = await repository.updateCategory(
        customCategory.id,
        validInput,
      );

      expect(result.name, 'Viagens');
      expect(result.icon, 'flight');
      expect(result.color, '#14B8A6');
    });

    test('preserves identity and owner', () async {
      final result = await repository.updateCategory(
        customCategory.id,
        validInput,
      );

      expect(result.id, customCategory.id);
      expect(result.userId, customCategory.userId);
      expect(result.type, customCategory.type);
    });

    test('allows editing default category', () async {
      final result = await repository.updateCategory(
        defaultCategory.id,
        validInput,
      );

      expect(result.name, 'Viagens');
      expect(result.isDefault, isTrue);
    });

    test('allows saving unchanged category', () async {
      final result = await repository.updateCategory(
        customCategory.id,
        CategoryInput.fromCategory(customCategory),
      );

      expect(result, customCategory);
    });

    test('rejects type change', () async {
      await expectLater(
        repository.updateCategory(
          customCategory.id,
          const CategoryInput(
            name: 'Academia',
            type: TransactionType.income,
            icon: 'wallet',
            color: '#059669',
          ),
        ),
        throwsA(categoryError(CategoryErrorCode.typeChangeNotAllowed)),
      );
    });

    test('rejects duplicate name on update', () async {
      await expectLater(
        repository.updateCategory(
          customCategory.id,
          CategoryInput.fromCategory(defaultCategory),
        ),
        throwsA(categoryError(CategoryErrorCode.duplicateName)),
      );
    });

    test('rejects update of unknown category', () async {
      await expectLater(
        repository.updateCategory('unknown-id', validInput),
        throwsA(categoryError(CategoryErrorCode.notFound)),
      );
    });

    test('rejects update of another user category', () async {
      await expectLater(
        repository.updateCategory(otherUserCategory.id, validInput),
        throwsA(categoryError(CategoryErrorCode.notFound)),
      );
    });
  });

  group('FakeCategoryRepository - Deletion', () {
    test('deletes custom category', () async {
      await repository.deleteCategory(customCategory.id);

      expect(await repository.getCategoryById(customCategory.id), isNull);

      expect(repository.categories, hasLength(3));
    });

    test('protects default category', () async {
      await expectLater(
        repository.deleteCategory(defaultCategory.id),
        throwsA(categoryError(CategoryErrorCode.defaultCategory)),
      );
    });

    test('protects linked category', () async {
      repository.markCategoryAsLinked(customCategory.id);

      await expectLater(
        repository.deleteCategory(customCategory.id),
        throwsA(categoryError(CategoryErrorCode.categoryInUse)),
      );

      expect(
        await repository.getCategoryById(customCategory.id),
        customCategory,
      );
    });

    test('allows deletion after removing link', () async {
      repository.markCategoryAsLinked(customCategory.id);
      repository.unmarkCategoryAsLinked(customCategory.id);

      await repository.deleteCategory(customCategory.id);

      expect(await repository.getCategoryById(customCategory.id), isNull);
    });

    test('rejects deletion of another user category', () async {
      await expectLater(
        repository.deleteCategory(otherUserCategory.id),
        throwsA(categoryError(CategoryErrorCode.notFound)),
      );
    });

    test('rejects deletion of unknown category', () async {
      await expectLater(
        repository.deleteCategory('unknown-id'),
        throwsA(categoryError(CategoryErrorCode.notFound)),
      );
    });
  });

  group('FakeCategoryRepository - Session and failures', () {
    test('rejects unauthenticated queries', () async {
      repository.userId = null;

      await expectLater(
        repository.getCategories(),
        throwsA(categoryError(CategoryErrorCode.unauthenticated)),
      );
    });

    test('rejects unauthenticated creation', () async {
      repository.userId = null;

      await expectLater(
        repository.createCategory(validInput),
        throwsA(categoryError(CategoryErrorCode.unauthenticated)),
      );
    });

    test('simulates unexpected errors', () async {
      repository.shouldFail = true;

      await expectLater(repository.getCategories(), throwsException);
    });

    test('simulates specific errors', () async {
      repository.operationError = const CategoryException(
        CategoryErrorCode.categoryInUse,
        'Category in use',
      );

      await expectLater(
        repository.deleteCategory(customCategory.id),
        throwsA(categoryError(CategoryErrorCode.categoryInUse)),
      );
    });

    test('rejects delayed operation after logout', () async {
      repository.operationDelay = const Duration(milliseconds: 20);

      final operation = repository.createCategory(validInput);

      repository.userId = null;

      await expectLater(
        operation,
        throwsA(categoryError(CategoryErrorCode.sessionChanged)),
      );

      expect(repository.categories, hasLength(4));
    });

    test('rejects delayed operation after user switch', () async {
      repository.operationDelay = const Duration(milliseconds: 20);

      final operation = repository.updateCategory(
        customCategory.id,
        validInput,
      );

      repository.userId = user2;

      await expectLater(
        operation,
        throwsA(categoryError(CategoryErrorCode.sessionChanged)),
      );

      expect(repository.categories, contains(customCategory));
    });

    test('resets operation counters', () async {
      await repository.getCategories();
      await repository.getCategoryById(customCategory.id);
      await repository.createCategory(validInput);

      await repository.updateCategory(
        customCategory.id,
        CategoryInput.fromCategory(customCategory),
      );

      await repository.deleteCategory(customCategory.id);

      repository.resetCounters();

      expect(repository.getCalls, 0);
      expect(repository.getByIdCalls, 0);
      expect(repository.createCalls, 0);
      expect(repository.updateCalls, 0);
      expect(repository.deleteCalls, 0);
    });
  });
}
