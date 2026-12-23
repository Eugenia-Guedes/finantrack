import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import 'package:finantrack/core/services/supabase_service.dart';
import 'package:finantrack/features/categories/data/repositories/supabase_category_repository.dart';
import 'package:finantrack/features/categories/domain/exceptions/category_exception.dart';
import 'package:finantrack/features/categories/domain/models/category_input.dart';
import 'package:finantrack/features/categories/domain/models/financial_category.dart';
import 'package:finantrack/features/transactions/data/repositories/supabase_transaction_repository.dart';
import 'package:finantrack/features/transactions/domain/models/transaction_input.dart';
import 'package:finantrack/features/transactions/domain/models/transaction_type.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  const email = String.fromEnvironment('TEST_USER_EMAIL');
  const password = String.fromEnvironment('TEST_USER_PASSWORD');

  const email2 = String.fromEnvironment('TEST_USER_2_EMAIL');
  const password2 = String.fromEnvironment('TEST_USER_2_PASSWORD');

  late SupabaseCategoryRepository repository;
  late SupabaseTransactionRepository transactionRepository;

  late String firstUserId;
  late String secondUserId;

  final createdCategoryIds = <String>{};
  final createdTransactionIds = <String>{};
  final createdBudgetIds = <String>{};
  final createdRecurringIds = <String>{};

  final prefix = 'FT CAT ${DateTime.now().microsecondsSinceEpoch}';

  Future<String> signIn(String userEmail, String userPassword) async {
    if (SupabaseService.isAuthenticated) {
      await SupabaseService.auth.signOut();
    }

    final response = await SupabaseService.auth.signInWithPassword(
      email: userEmail,
      password: userPassword,
    );

    if (response.user == null || response.session == null) {
      throw StateError('Não foi possível autenticar o usuário de teste.');
    }

    return response.user!.id;
  }

  Future<void> ensureFirstUser() async {
    if (SupabaseService.currentUser?.id != firstUserId ||
        !SupabaseService.isAuthenticated) {
      await signIn(email, password);
    }
  }

  CategoryInput input(
    String suffix, {
    TransactionType type = TransactionType.expense,
    String icon = 'fitness_center',
    String color = '#8B5CF6',
  }) {
    return CategoryInput(
      name: '$prefix $suffix',
      type: type,
      icon: icon,
      color: color,
    );
  }

  Future<FinancialCategory> createCategory(
    String suffix, {
    TransactionType type = TransactionType.expense,
  }) async {
    final category = await repository.createCategory(input(suffix, type: type));

    createdCategoryIds.add(category.id);

    return category;
  }

  Matcher categoryError(CategoryErrorCode code) {
    return throwsA(
      isA<CategoryException>().having((error) => error.code, 'code', code),
    );
  }

  Future<void> cleanupTable(String table, Set<String> ids) async {
    for (final id in ids.toList()) {
      await SupabaseService.client
          .from(table)
          .delete()
          .eq('user_id', firstUserId)
          .eq('id', id);

      final remaining = await SupabaseService.client
          .from(table)
          .select('id')
          .eq('user_id', firstUserId)
          .eq('id', id);

      expect(remaining, isEmpty, reason: 'Falha na limpeza de $table: $id');

      ids.remove(id);
    }
  }

  Future<void> cleanup() async {
    if (createdCategoryIds.isEmpty &&
        createdTransactionIds.isEmpty &&
        createdBudgetIds.isEmpty &&
        createdRecurringIds.isEmpty) {
      return;
    }

    await ensureFirstUser();

    await cleanupTable('transactions', createdTransactionIds);

    await cleanupTable('budgets', createdBudgetIds);

    await cleanupTable('recurring_transactions', createdRecurringIds);

    await cleanupTable('categories', createdCategoryIds);
  }

  setUpAll(() async {
    if (email.isEmpty ||
        password.isEmpty ||
        email2.isEmpty ||
        password2.isEmpty) {
      throw StateError('Credenciais de teste não configuradas.');
    }

    await SupabaseService.initialize();

    repository = SupabaseCategoryRepository(SupabaseService.client);

    transactionRepository = SupabaseTransactionRepository(
      SupabaseService.client,
    );

    secondUserId = await signIn(email2, password2);

    firstUserId = await signIn(email, password);

    expect(firstUserId, isNot(secondUserId));
  });

  setUp(() async {
    await ensureFirstUser();
  });

  tearDown(() async {
    await cleanup();
  });

  tearDownAll(() async {
    try {
      await cleanup();
    } finally {
      if (SupabaseService.isAuthenticated) {
        await SupabaseService.auth.signOut();
      }
    }
  });

  // ==================================================
  // 1. CATEGORIAS PADRAO
  // ==================================================

  testWidgets('01 - Recupera as 18 categorias padrão', (tester) async {
    final categories = await repository.getCategories();

    final defaults = categories
        .where((category) => category.isDefault)
        .toList();

    expect(defaults.length, 18);

    expect(
      defaults
          .where((category) => category.type == TransactionType.income)
          .length,
      6,
    );

    expect(
      defaults
          .where((category) => category.type == TransactionType.expense)
          .length,
      12,
    );

    expect(
      categories.every((category) => category.userId == firstUserId),
      isTrue,
    );
  });

  // ==================================================
  // 2. FILTRO POR TIPO
  // ==================================================

  testWidgets('02 - Filtra categorias por tipo', (tester) async {
    final incomes = await repository.getCategories(
      type: TransactionType.income,
    );

    final expenses = await repository.getCategories(
      type: TransactionType.expense,
    );

    expect(incomes.length, greaterThanOrEqualTo(6));
    expect(expenses.length, greaterThanOrEqualTo(12));

    expect(
      incomes.every((category) => category.type == TransactionType.income),
      isTrue,
    );

    expect(
      expenses.every((category) => category.type == TransactionType.expense),
      isTrue,
    );
  });

  // ==================================================
  // 3. CONSULTA INDIVIDUAL
  // ==================================================

  testWidgets('03 - Recupera categoria pelo ID', (tester) async {
    final created = await createCategory('Consulta');

    final saved = await repository.getCategoryById(created.id);

    expect(saved, isNotNull);
    expect(saved!.id, created.id);
    expect(saved.name, created.name);
    expect(saved.userId, firstUserId);
    expect(saved.type, created.type);
  });

  // ==================================================
  // 4. CADASTRO
  // ==================================================

  testWidgets('04 - Cria categoria personalizada', (tester) async {
    final created = await createCategory('Cadastro');

    expect(created.id, isNotEmpty);
    expect(created.userId, firstUserId);
    expect(created.name, '$prefix Cadastro');
    expect(created.type, TransactionType.expense);
    expect(created.icon, 'fitness_center');
    expect(created.color, '#8B5CF6');
    expect(created.isDefault, isFalse);

    final categories = await repository.getCategories();

    expect(categories.any((category) => category.id == created.id), isTrue);
  });

  // ==================================================
  // 5. ATUALIZACAO
  // ==================================================

  testWidgets('05 - Atualiza nome, ícone e cor', (tester) async {
    final created = await createCategory('Original');

    final updated = await repository.updateCategory(
      created.id,
      input('Atualizada', icon: 'shopping_cart', color: '#F97316'),
    );

    expect(updated.id, created.id);
    expect(updated.userId, created.userId);
    expect(updated.type, created.type);
    expect(updated.isDefault, isFalse);
    expect(updated.name, '$prefix Atualizada');
    expect(updated.icon, 'shopping_cart');
    expect(updated.color, '#F97316');

    final saved = await repository.getCategoryById(created.id);

    expect(saved!.name, updated.name);
    expect(saved.icon, updated.icon);
    expect(saved.color, updated.color);
  });

  // ==================================================
  // 6. EXCLUSAO
  // ==================================================

  testWidgets('06 - Exclui categoria personalizada', (tester) async {
    final created = await createCategory('Excluir');

    await repository.deleteCategory(created.id);

    expect(await repository.getCategoryById(created.id), isNull);

    final directQuery = await SupabaseService.client
        .from('categories')
        .select('id')
        .eq('id', created.id);

    expect(directQuery, isEmpty);

    createdCategoryIds.remove(created.id);
  });

  // ==================================================
  // 7. DUPLICIDADE EXATA
  // ==================================================

  testWidgets('07 - Rejeita nome duplicado', (tester) async {
    await createCategory('Duplicada');

    await expectLater(
      createCategory('Duplicada'),
      categoryError(CategoryErrorCode.duplicateName),
    );
  });

  // ==================================================
  // 8. DUPLICIDADE SEM DIFERENCA DE MAIUSCULAS
  // ==================================================

  testWidgets('08 - Rejeita duplicidade case-insensitive', (tester) async {
    await createCategory('Academia');

    await expectLater(
      createCategory('ACADEMIA'),
      categoryError(CategoryErrorCode.duplicateName),
    );
  });

  // ==================================================
  // 9. NOMES IGUAIS EM TIPOS DIFERENTES
  // ==================================================

  testWidgets('09 - Permite nomes iguais em tipos diferentes', (tester) async {
    final expense = await createCategory(
      'Mesmo nome',
      type: TransactionType.expense,
    );

    final income = await createCategory(
      'Mesmo nome',
      type: TransactionType.income,
    );

    expect(expense.name, income.name);
    expect(expense.id, isNot(income.id));
    expect(expense.type, isNot(income.type));
  });

  // ==================================================
  // 10. TIPO IMUTAVEL
  // ==================================================

  testWidgets('10 - Impede alteração do tipo', (tester) async {
    final created = await createCategory('Tipo fixo');

    await expectLater(
      repository.updateCategory(
        created.id,
        input('Tipo alterado', type: TransactionType.income),
      ),
      categoryError(CategoryErrorCode.typeChangeNotAllowed),
    );

    final saved = await repository.getCategoryById(created.id);

    expect(saved!.type, TransactionType.expense);
    expect(saved.name, created.name);
  });

  // ==================================================
  // 11. PROTECAO DE CATEGORIA PADRAO
  // ==================================================

  testWidgets('11 - Impede exclusão de categoria padrão', (tester) async {
    final categories = await repository.getCategories();

    final category = categories.firstWhere((category) => category.isDefault);

    await expectLater(
      repository.deleteCategory(category.id),
      categoryError(CategoryErrorCode.defaultCategory),
    );

    expect(await repository.getCategoryById(category.id), isNotNull);
  });

  // ==================================================
  // 12. VINCULO COM TRANSACAO
  // ==================================================

  testWidgets('12 - Protege categoria vinculada a transação', (tester) async {
    final category = await createCategory('Transacao');

    final transaction = await transactionRepository.createTransaction(
      TransactionInput(
        categoryId: category.id,
        description: '$prefix Transacao vinculada',
        amountInCents: 12550,
        type: TransactionType.expense,
        transactionDate: DateTime(2099, 6, 15),
      ),
    );

    createdTransactionIds.add(transaction.id);

    await expectLater(
      repository.deleteCategory(category.id),
      categoryError(CategoryErrorCode.categoryInUse),
    );

    expect(await repository.getCategoryById(category.id), isNotNull);

    await transactionRepository.deleteTransaction(transaction.id);

    createdTransactionIds.remove(transaction.id);

    await repository.deleteCategory(category.id);

    expect(await repository.getCategoryById(category.id), isNull);

    createdCategoryIds.remove(category.id);
  });

  // ==================================================
  // 13. ISOLAMENTO DA LISTAGEM
  // ==================================================

  testWidgets('13 - Isola categorias entre usuários', (tester) async {
    final created = await createCategory('Isolamento');

    await signIn(email2, password2);

    expect(SupabaseService.currentUser?.id, secondUserId);

    final categories = await repository.getCategories();

    expect(categories.length, greaterThanOrEqualTo(18));

    expect(
      categories.every((category) => category.userId == secondUserId),
      isTrue,
    );

    expect(categories.any((category) => category.id == created.id), isFalse);

    final directQuery = await SupabaseService.client
        .from('categories')
        .select('id')
        .eq('id', created.id);

    expect(directQuery, isEmpty);
  });

  // ==================================================
  // 14. CONSULTA DE OUTRO USUARIO
  // ==================================================

  testWidgets('14 - Bloqueia consulta de categoria alheia', (tester) async {
    final created = await createCategory('Privada');

    await signIn(email2, password2);

    expect(await repository.getCategoryById(created.id), isNull);
  });

  // ==================================================
  // 15. EDICAO DE OUTRO USUARIO
  // ==================================================

  testWidgets('15 - Bloqueia edição de categoria alheia', (tester) async {
    final created = await createCategory('Protegida');

    await signIn(email2, password2);

    await expectLater(
      repository.updateCategory(created.id, input('Alteracao indevida')),
      categoryError(CategoryErrorCode.notFound),
    );

    await ensureFirstUser();

    final saved = await repository.getCategoryById(created.id);

    expect(saved!.name, created.name);
    expect(saved.icon, created.icon);
    expect(saved.color, created.color);
  });

  // ==================================================
  // 16. EXCLUSAO DE OUTRO USUARIO
  // ==================================================

  testWidgets('16 - Bloqueia exclusão de categoria alheia', (tester) async {
    final created = await createCategory('Nao excluir');

    await signIn(email2, password2);

    await expectLater(
      repository.deleteCategory(created.id),
      categoryError(CategoryErrorCode.notFound),
    );

    await ensureFirstUser();

    expect(await repository.getCategoryById(created.id), isNotNull);
  });

  // ==================================================
  // 17. OPERACOES SEM AUTENTICACAO
  // ==================================================

  testWidgets('17 - Bloqueia operações sem autenticação', (tester) async {
    final created = await createCategory('Sem sessao');

    await SupabaseService.auth.signOut();

    expect(SupabaseService.isAuthenticated, isFalse);

    final unauthorized = categoryError(CategoryErrorCode.unauthenticated);

    await expectLater(repository.getCategories(), unauthorized);

    await expectLater(repository.getCategoryById(created.id), unauthorized);

    await expectLater(createCategory('Cadastro anonimo'), unauthorized);

    await expectLater(
      repository.updateCategory(created.id, input('Edicao anonima')),
      unauthorized,
    );

    await expectLater(repository.deleteCategory(created.id), unauthorized);
  });

  // ==================================================
  // 18. VINCULO COM ORCAMENTO
  // ==================================================

  testWidgets('18 - Protege categoria vinculada a orçamento', (tester) async {
    final category = await createCategory('Orcamento');

    final budget = await SupabaseService.client
        .from('budgets')
        .insert({
          'user_id': firstUserId,
          'category_id': category.id,
          'category_type': 'expense',
          'amount': 500.00,
          'month': 6,
          'year': 2099,
        })
        .select('id')
        .single();

    final budgetId = budget['id'] as String;

    createdBudgetIds.add(budgetId);

    await expectLater(
      repository.deleteCategory(category.id),
      categoryError(CategoryErrorCode.categoryInUse),
    );

    expect(await repository.getCategoryById(category.id), isNotNull);

    await cleanupTable('budgets', createdBudgetIds);

    await repository.deleteCategory(category.id);

    expect(await repository.getCategoryById(category.id), isNull);

    createdCategoryIds.remove(category.id);
  });

  // ==================================================
  // 19. VINCULO COM RECORRENCIA
  // ==================================================

  testWidgets('19 - Protege categoria vinculada a recorrência', (tester) async {
    final category = await createCategory('Recorrencia');

    final recurring = await SupabaseService.client
        .from('recurring_transactions')
        .insert({
          'user_id': firstUserId,
          'category_id': category.id,
          'description': '$prefix Recorrencia vinculada',
          'amount': 150.00,
          'type': 'expense',
          'frequency': 'monthly',
          'start_date': '2099-06-15',
          'next_execution_date': '2099-06-15',
          'is_active': false,
        })
        .select('id')
        .single();

    final recurringId = recurring['id'] as String;

    createdRecurringIds.add(recurringId);

    await expectLater(
      repository.deleteCategory(category.id),
      categoryError(CategoryErrorCode.categoryInUse),
    );

    expect(await repository.getCategoryById(category.id), isNotNull);

    await cleanupTable('recurring_transactions', createdRecurringIds);

    await repository.deleteCategory(category.id);

    expect(await repository.getCategoryById(category.id), isNull);

    createdCategoryIds.remove(category.id);
  });
}
