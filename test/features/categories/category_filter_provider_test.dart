import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:finantrack/features/auth/presentation/providers/auth_provider.dart';
import 'package:finantrack/features/categories/domain/models/financial_category.dart';
import 'package:finantrack/features/categories/presentation/providers/category_provider.dart';
import 'package:finantrack/features/categories/presentation/providers/category_filter_provider.dart';
import 'package:finantrack/features/categories/presentation/providers/category_summary_provider.dart';
import 'package:finantrack/features/transactions/domain/models/transaction_type.dart';

import '../auth/fakes/fake_auth_repository.dart';
import 'fakes/fake_category_repository.dart';

void main() {
  late ProviderContainer container;
  late FakeAuthRepository authRepository;
  late FakeCategoryRepository repository;
  late CategoryFilterNotifier notifier;

  const userId = 'test-user-001';

  const categories = [
    FinancialCategory(
      id: '1',
      userId: userId,
      name: 'Salário',
      type: TransactionType.income,
      icon: 'wallet',
      color: '#10B981',
      isDefault: true,
    ),
    FinancialCategory(
      id: '2',
      userId: userId,
      name: 'Academia',
      type: TransactionType.expense,
      icon: 'fitness_center',
      color: '#8B5CF6',
    ),
    FinancialCategory(
      id: '3',
      userId: userId,
      name: 'Alimentação',
      type: TransactionType.expense,
      icon: 'restaurant',
      color: '#3B82F6',
      isDefault: true,
    ),
    FinancialCategory(
      id: '4',
      userId: userId,
      name: 'Freelance',
      type: TransactionType.income,
      icon: 'work',
      color: '#059669',
      isDefault: true,
    ),
    FinancialCategory(
      id: '5',
      userId: userId,
      name: 'Viagens',
      type: TransactionType.expense,
      icon: 'flight',
      color: '#14B8A6',
    ),
    FinancialCategory(
      id: '6',
      userId: 'test-user-002',
      name: 'Categoria privada',
      type: TransactionType.expense,
      icon: 'category',
      color: '#EF4444',
    ),
  ];

  List<FinancialCategory> filtered() {
    return container.read(filteredCategoriesProvider).requireValue;
  }

  setUp(() async {
    authRepository = FakeAuthRepository();

    repository = FakeCategoryRepository();
    repository.seed(categories);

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

    container.listen(
      filteredCategoriesProvider,
      (_, _) {},
      fireImmediately: true,
    );

    container.listen(categorySummaryProvider, (_, _) {}, fireImmediately: true);

    await container.read(categoriesProvider.future);
    await container.pump();

    notifier = container.read(categoryFilterProvider.notifier);
  });

  tearDown(() async {
    container.dispose();
    await authRepository.dispose();
  });

  group('CategoryFilterProvider', () {
    test('starts without filters', () {
      final filter = container.read(categoryFilterProvider);

      expect(filter.hasActiveFilters, isFalse);
    });

    test('returns all authenticated user categories', () {
      expect(filtered(), hasLength(5));
    });

    test('does not expose another user category', () {
      expect(filtered().every((category) => category.userId == userId), isTrue);
    });

    test('sorts categories alphabetically', () {
      expect(filtered().map((category) => category.name), [
        'Academia',
        'Alimentação',
        'Freelance',
        'Salário',
        'Viagens',
      ]);
    });

    test('filters income categories', () {
      notifier.setType(TransactionType.income);

      expect(filtered(), hasLength(2));
      expect(filtered().every((category) => category.isIncome), isTrue);
    });

    test('filters expense categories', () {
      notifier.setType(TransactionType.expense);

      expect(filtered(), hasLength(3));
      expect(filtered().every((category) => category.isExpense), isTrue);
    });

    test('clears type filter', () {
      notifier.setType(TransactionType.expense);
      notifier.setType(null);

      expect(filtered(), hasLength(5));
    });

    test('searches category name', () {
      notifier.setSearch('Academia');

      expect(filtered(), hasLength(1));
      expect(filtered().single.name, 'Academia');
    });

    test('supports partial name search', () {
      notifier.setSearch('via');

      expect(filtered().single.name, 'Viagens');
    });

    test('supports case insensitive search', () {
      notifier.setSearch('ACADEMIA');

      expect(filtered().single.name, 'Academia');
    });

    test('ignores surrounding whitespace', () {
      notifier.setSearch('  Academia  ');

      expect(filtered().single.name, 'Academia');
    });

    test('ignores whitespace only search', () {
      notifier.setSearch('   ');

      expect(filtered(), hasLength(5));
    });

    test('combines search and type filters', () {
      notifier.setType(TransactionType.expense);
      notifier.setSearch('Academia');

      expect(filtered().single.name, 'Academia');
    });

    test('returns empty for incompatible type and search', () {
      notifier.setType(TransactionType.income);
      notifier.setSearch('Academia');

      expect(filtered(), isEmpty);
    });

    test('returns empty for unknown category', () {
      notifier.setSearch('Categoria inexistente');

      expect(filtered(), isEmpty);
    });

    test('clears all filters', () {
      notifier.setType(TransactionType.expense);
      notifier.setSearch('Academia');
      notifier.clearFilters();

      expect(filtered(), hasLength(5));

      expect(container.read(categoryFilterProvider).hasActiveFilters, isFalse);
    });

    test('returns immutable filtered list', () {
      expect(() => filtered().clear(), throwsUnsupportedError);
    });

    test('resets filters after logout', () async {
      notifier.setType(TransactionType.expense);
      notifier.setSearch('Academia');

      await authRepository.signOut();
      await container.pump();

      repository.userId = null;

      expect(container.read(categoryFilterProvider).hasActiveFilters, isFalse);
    });

    test('hides filtered categories after logout', () async {
      await authRepository.signOut();
      await container.pump();

      repository.userId = null;

      await container.read(categoriesProvider.future);
      await container.pump();

      expect(filtered(), isEmpty);
    });
  });

  group('CategorySummaryProvider', () {
    test('calculates total category count', () {
      final summary = container.read(categorySummaryProvider).requireValue;

      expect(summary.totalCount, 5);
    });

    test('calculates income and expense counts', () {
      final summary = container.read(categorySummaryProvider).requireValue;

      expect(summary.incomeCount, 2);
      expect(summary.expenseCount, 3);
    });

    test('calculates default and custom counts', () {
      final summary = container.read(categorySummaryProvider).requireValue;

      expect(summary.defaultCount, 3);
      expect(summary.customCount, 2);
    });

    test('summary is independent of type filter', () {
      notifier.setType(TransactionType.income);

      final summary = container.read(categorySummaryProvider).requireValue;

      expect(filtered(), hasLength(2));
      expect(summary.totalCount, 5);
    });

    test('summary is independent of search filter', () {
      notifier.setSearch('Academia');

      final summary = container.read(categorySummaryProvider).requireValue;

      expect(filtered(), hasLength(1));
      expect(summary.totalCount, 5);
    });

    test('summary is empty after logout', () async {
      await authRepository.signOut();
      await container.pump();

      repository.userId = null;

      await container.read(categoriesProvider.future);
      await container.pump();

      final summary = container.read(categorySummaryProvider).requireValue;

      expect(summary.totalCount, 0);
      expect(summary.incomeCount, 0);
      expect(summary.expenseCount, 0);
    });
  });
}
