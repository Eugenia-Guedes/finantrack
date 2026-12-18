import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import 'package:finantrack/core/services/supabase_service.dart';

import 'package:finantrack/features/categories/data/repositories/supabase_category_repository.dart';

import 'package:finantrack/features/transactions/data/repositories/supabase_transaction_repository.dart';
import 'package:finantrack/features/transactions/domain/models/financial_transaction.dart';
import 'package:finantrack/features/transactions/domain/models/transaction_input.dart';
import 'package:finantrack/features/transactions/domain/models/transaction_type.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  const email = String.fromEnvironment('TEST_USER_EMAIL');
  const password = String.fromEnvironment('TEST_USER_PASSWORD');

  const email2 = String.fromEnvironment('TEST_USER_2_EMAIL');
  const password2 = String.fromEnvironment('TEST_USER_2_PASSWORD');

  late SupabaseCategoryRepository categoryRepository;
  late SupabaseTransactionRepository transactionRepository;

  late String firstUserId;
  late String secondUserId;

  final createdTransactionIds = <String>{};

  final testPrefix =
      'FinanTrack integration ${DateTime.now().microsecondsSinceEpoch}';

  final testDate = DateTime(2099, 6, 15);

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

  Future<FinancialTransaction> createTestTransaction({
    required String categoryId,
    required TransactionType type,
    required int amountInCents,
    required String description,
    DateTime? date,
    String? notes,
  }) async {
    final transaction = await transactionRepository.createTransaction(
      TransactionInput(
        categoryId: categoryId,
        description: '$testPrefix $description',
        amountInCents: amountInCents,
        type: type,
        transactionDate: date ?? testDate,
        notes: notes,
      ),
    );

    createdTransactionIds.add(transaction.id);

    return transaction;
  }

  setUpAll(() async {
    if (email.isEmpty ||
        password.isEmpty ||
        email2.isEmpty ||
        password2.isEmpty) {
      throw StateError('Credenciais de teste não configuradas.');
    }

    await SupabaseService.initialize();

    categoryRepository = SupabaseCategoryRepository(SupabaseService.client);

    transactionRepository = SupabaseTransactionRepository(
      SupabaseService.client,
    );

    secondUserId = await signIn(email2, password2);

    firstUserId = await signIn(email, password);

    expect(firstUserId, isNot(secondUserId));
  });

  setUp(() async {
    if (SupabaseService.currentUser?.id != firstUserId ||
        !SupabaseService.isAuthenticated) {
      await signIn(email, password);
    }
  });

  tearDown(() async {
    if (createdTransactionIds.isEmpty) {
      return;
    }

    if (SupabaseService.currentUser?.id != firstUserId ||
        !SupabaseService.isAuthenticated) {
      await signIn(email, password);
    }

    for (final id in createdTransactionIds.toList()) {
      await SupabaseService.client
          .from('transactions')
          .delete()
          .eq('user_id', firstUserId)
          .eq('id', id);

      createdTransactionIds.remove(id);
    }
  });

  tearDownAll(() async {
    if (SupabaseService.isAuthenticated) {
      await SupabaseService.auth.signOut();
    }
  });

  // ==================================================
  // 1. AUTENTICAÇÃO
  // ==================================================

  testWidgets('01 - Mantém sessão autenticada', (tester) async {
    expect(SupabaseService.isAuthenticated, isTrue);

    expect(SupabaseService.currentUser?.id, firstUserId);

    expect(SupabaseService.currentSession, isNotNull);
  });

  // ==================================================
  // 2. CONSULTA DE CATEGORIAS
  // ==================================================

  testWidgets('02 - Recupera categorias reais do usuário', (tester) async {
    final categories = await categoryRepository.getCategories();

    expect(categories.length, greaterThanOrEqualTo(18));

    expect(
      categories.every((category) => category.userId == firstUserId),
      isTrue,
    );

    expect(
      categories.any((category) => category.name == 'Alimentação'),
      isTrue,
    );

    expect(categories.any((category) => category.name == 'Salário'), isTrue);
  });

  // ==================================================
  // 3. FILTRO DE CATEGORIAS
  // ==================================================

  testWidgets('03 - Filtra categorias por tipo', (tester) async {
    final incomeCategories = await categoryRepository.getCategories(
      type: TransactionType.income,
    );

    final expenseCategories = await categoryRepository.getCategories(
      type: TransactionType.expense,
    );

    expect(incomeCategories.length, greaterThanOrEqualTo(6));

    expect(expenseCategories.length, greaterThanOrEqualTo(12));

    expect(incomeCategories.every((category) => category.isIncome), isTrue);

    expect(expenseCategories.every((category) => category.isExpense), isTrue);
  });

  // ==================================================
  // 4. CADASTRO
  // ==================================================

  testWidgets('04 - Cadastra transação preservando os centavos', (
    tester,
  ) async {
    final categories = await categoryRepository.getCategories(
      type: TransactionType.expense,
    );

    final category = categories.first;

    final transaction = await createTestTransaction(
      categoryId: category.id,
      type: TransactionType.expense,
      amountInCents: 12550,
      description: 'Cadastro',
      notes: 'Observação de integração',
    );

    expect(transaction.id, isNotEmpty);
    expect(transaction.userId, firstUserId);
    expect(transaction.categoryId, category.id);
    expect(transaction.amountInCents, 12550);
    expect(transaction.amount, 125.50);
    expect(transaction.signedAmountInCents, -12550);
    expect(transaction.isExpense, isTrue);

    expect(transaction.notes, 'Observação de integração');
  });

  // ==================================================
  // 5. CONSULTA INDIVIDUAL
  // ==================================================

  testWidgets('05 - Recupera transação pelo identificador', (tester) async {
    final categories = await categoryRepository.getCategories(
      type: TransactionType.expense,
    );

    final created = await createTestTransaction(
      categoryId: categories.first.id,
      type: TransactionType.expense,
      amountInCents: 9999,
      description: 'Consulta individual',
    );

    final saved = await transactionRepository.getTransactionById(created.id);

    expect(saved, isNotNull);
    expect(saved!.id, created.id);
    expect(saved.description, created.description);
    expect(saved.amountInCents, 9999);
    expect(saved.userId, firstUserId);
  });

  // ==================================================
  // 6. LISTAGEM
  // ==================================================

  testWidgets('06 - Lista transações reais do usuário', (tester) async {
    final categories = await categoryRepository.getCategories(
      type: TransactionType.expense,
    );

    final created = await createTestTransaction(
      categoryId: categories.first.id,
      type: TransactionType.expense,
      amountInCents: 5000,
      description: 'Listagem',
    );

    final transactions = await transactionRepository.getTransactions(
      startDate: testDate,
      endDate: testDate,
      limit: 100,
    );

    expect(
      transactions.any((transaction) => transaction.id == created.id),
      isTrue,
    );

    expect(
      transactions.every((transaction) => transaction.userId == firstUserId),
      isTrue,
    );
  });

  // ==================================================
  // 7. FILTRO POR TIPO
  // ==================================================

  testWidgets('07 - Filtra receitas e despesas', (tester) async {
    final incomeCategories = await categoryRepository.getCategories(
      type: TransactionType.income,
    );

    final expenseCategories = await categoryRepository.getCategories(
      type: TransactionType.expense,
    );

    final income = await createTestTransaction(
      categoryId: incomeCategories.first.id,
      type: TransactionType.income,
      amountInCents: 100000,
      description: 'Receita',
    );

    final expense = await createTestTransaction(
      categoryId: expenseCategories.first.id,
      type: TransactionType.expense,
      amountInCents: 25000,
      description: 'Despesa',
    );

    final incomes = await transactionRepository.getTransactions(
      type: TransactionType.income,
      startDate: testDate,
      endDate: testDate,
      limit: 100,
    );

    final expenses = await transactionRepository.getTransactions(
      type: TransactionType.expense,
      startDate: testDate,
      endDate: testDate,
      limit: 100,
    );

    expect(incomes.any((item) => item.id == income.id), isTrue);

    expect(incomes.any((item) => item.id == expense.id), isFalse);

    expect(expenses.any((item) => item.id == expense.id), isTrue);

    expect(expenses.any((item) => item.id == income.id), isFalse);

    expect(incomes.every((item) => item.isIncome), isTrue);

    expect(expenses.every((item) => item.isExpense), isTrue);
  });

  // ==================================================
  // 8. FILTRO POR CATEGORIA
  // ==================================================

  testWidgets('08 - Filtra transações por categoria', (tester) async {
    final categories = await categoryRepository.getCategories(
      type: TransactionType.expense,
    );

    final first = await createTestTransaction(
      categoryId: categories[0].id,
      type: TransactionType.expense,
      amountInCents: 10000,
      description: 'Categoria A',
    );

    final second = await createTestTransaction(
      categoryId: categories[1].id,
      type: TransactionType.expense,
      amountInCents: 20000,
      description: 'Categoria B',
    );

    final transactions = await transactionRepository.getTransactions(
      categoryId: categories[0].id,
      startDate: testDate,
      endDate: testDate,
      limit: 100,
    );

    expect(transactions.any((item) => item.id == first.id), isTrue);

    expect(transactions.any((item) => item.id == second.id), isFalse);

    expect(
      transactions.every((item) => item.categoryId == categories[0].id),
      isTrue,
    );
  });

  // ==================================================
  // 9. FILTRO POR PERÍODO
  // ==================================================

  testWidgets('09 - Filtra transações por intervalo inclusivo', (tester) async {
    final categories = await categoryRepository.getCategories(
      type: TransactionType.expense,
    );

    final categoryId = categories.first.id;

    final before = await createTestTransaction(
      categoryId: categoryId,
      type: TransactionType.expense,
      amountInCents: 1000,
      description: 'Antes do período',
      date: DateTime(2099, 6, 9),
    );

    final start = await createTestTransaction(
      categoryId: categoryId,
      type: TransactionType.expense,
      amountInCents: 2000,
      description: 'Início do período',
      date: DateTime(2099, 6, 10),
    );

    final end = await createTestTransaction(
      categoryId: categoryId,
      type: TransactionType.expense,
      amountInCents: 3000,
      description: 'Final do período',
      date: DateTime(2099, 6, 20),
    );

    final after = await createTestTransaction(
      categoryId: categoryId,
      type: TransactionType.expense,
      amountInCents: 4000,
      description: 'Depois do período',
      date: DateTime(2099, 6, 21),
    );

    final transactions = await transactionRepository.getTransactions(
      startDate: DateTime(2099, 6, 10),
      endDate: DateTime(2099, 6, 20),
      limit: 100,
    );

    final ids = transactions.map((transaction) => transaction.id).toSet();

    expect(ids, contains(start.id));
    expect(ids, contains(end.id));

    expect(ids, isNot(contains(before.id)));
    expect(ids, isNot(contains(after.id)));
  });

  // ==================================================
  // 10. PAGINAÇÃO
  // ==================================================

  testWidgets('10 - Valida limite, deslocamento e ordenação', (tester) async {
    final categories = await categoryRepository.getCategories(
      type: TransactionType.expense,
    );

    final categoryId = categories.first.id;

    for (var index = 1; index <= 5; index++) {
      await createTestTransaction(
        categoryId: categoryId,
        type: TransactionType.expense,
        amountInCents: index * 1000,
        description: 'Paginação $index',
        date: DateTime(2099, 7, index),
      );
    }

    final all = await transactionRepository.getTransactions(
      startDate: DateTime(2099, 7, 1),
      endDate: DateTime(2099, 7, 5),
      limit: 100,
    );

    final firstPage = await transactionRepository.getTransactions(
      startDate: DateTime(2099, 7, 1),
      endDate: DateTime(2099, 7, 5),
      limit: 2,
      offset: 0,
    );

    final secondPage = await transactionRepository.getTransactions(
      startDate: DateTime(2099, 7, 1),
      endDate: DateTime(2099, 7, 5),
      limit: 2,
      offset: 2,
    );

    expect(all.length, greaterThanOrEqualTo(5));
    expect(firstPage.length, 2);
    expect(secondPage.length, 2);

    expect(
      firstPage.map((item) => item.id).toList(),
      all.take(2).map((item) => item.id).toList(),
    );

    expect(
      secondPage.map((item) => item.id).toList(),
      all.skip(2).take(2).map((item) => item.id).toList(),
    );

    final firstIds = firstPage.map((item) => item.id).toSet();

    final secondIds = secondPage.map((item) => item.id).toSet();

    expect(firstIds.intersection(secondIds), isEmpty);
  });

  // ==================================================
  // 11. EDIÇÃO
  // ==================================================

  testWidgets('11 - Atualiza transação preservando identidade', (tester) async {
    final categories = await categoryRepository.getCategories(
      type: TransactionType.expense,
    );

    final created = await createTestTransaction(
      categoryId: categories.first.id,
      type: TransactionType.expense,
      amountInCents: 12550,
      description: 'Antes da edição',
    );

    final updated = await transactionRepository.updateTransaction(
      created.id,
      TransactionInput(
        categoryId: categories[1].id,
        description: '$testPrefix Editada',
        amountInCents: 15075,
        type: TransactionType.expense,
        transactionDate: DateTime(2099, 6, 16),
        notes: 'Observação atualizada',
      ),
    );

    expect(updated.id, created.id);
    expect(updated.userId, firstUserId);
    expect(updated.createdAt, created.createdAt);
    expect(updated.amountInCents, 15075);
    expect(updated.categoryId, categories[1].id);
    expect(updated.notes, 'Observação atualizada');

    expect(updated.description, '$testPrefix Editada');

    expect(
      FinancialTransaction.formatDate(updated.transactionDate),
      '2099-06-16',
    );

    final saved = await transactionRepository.getTransactionById(created.id);

    expect(saved, isNotNull);
    expect(saved!.amountInCents, 15075);
  });

  // ==================================================
  // 12. ISOLAMENTO ENTRE USUÁRIOS
  // ==================================================

  testWidgets('12 - Impede acesso aos dados de outro usuário', (tester) async {
    final categories = await categoryRepository.getCategories(
      type: TransactionType.expense,
    );

    final category = categories.first;

    final created = await createTestTransaction(
      categoryId: category.id,
      type: TransactionType.expense,
      amountInCents: 10000,
      description: 'Isolamento',
    );

    try {
      await signIn(email2, password2);

      expect(SupabaseService.currentUser?.id, secondUserId);

      final foreignTransaction = await transactionRepository.getTransactionById(
        created.id,
      );

      expect(foreignTransaction, isNull);

      final foreignCategory = await categoryRepository.getCategoryById(
        category.id,
      );

      expect(foreignCategory, isNull);

      final transactions = await transactionRepository.getTransactions(
        startDate: testDate,
        endDate: testDate,
        limit: 100,
      );

      expect(transactions.any((item) => item.id == created.id), isFalse);

      expect(transactions.every((item) => item.userId == secondUserId), isTrue);

      final secondCategories = await categoryRepository.getCategories(
        type: TransactionType.expense,
      );

      await expectLater(
        transactionRepository.updateTransaction(
          created.id,
          TransactionInput(
            categoryId: secondCategories.first.id,
            description: '$testPrefix Alteração indevida',
            amountInCents: 99999,
            type: TransactionType.expense,
            transactionDate: testDate,
          ),
        ),
        throwsA(isA<StateError>()),
      );

      await expectLater(
        transactionRepository.deleteTransaction(created.id),
        throwsA(isA<StateError>()),
      );

      // Consulta direta para validar também o RLS.

      final directQuery = await SupabaseService.client
          .from('transactions')
          .select('id')
          .eq('id', created.id);

      expect(directQuery, isEmpty);
    } finally {
      await signIn(email, password);
    }

    final original = await transactionRepository.getTransactionById(created.id);

    expect(original, isNotNull);
    expect(original!.amountInCents, 10000);
    expect(original.description, created.description);
  });

  // ==================================================
  // 13. EXCLUSÃO
  // ==================================================

  testWidgets('13 - Exclui transação permanentemente', (tester) async {
    final categories = await categoryRepository.getCategories(
      type: TransactionType.expense,
    );

    final created = await createTestTransaction(
      categoryId: categories.first.id,
      type: TransactionType.expense,
      amountInCents: 10000,
      description: 'Exclusão',
    );

    await transactionRepository.deleteTransaction(created.id);

    final deleted = await transactionRepository.getTransactionById(created.id);

    expect(deleted, isNull);

    final directQuery = await SupabaseService.client
        .from('transactions')
        .select('id')
        .eq('id', created.id);

    expect(directQuery, isEmpty);

    createdTransactionIds.remove(created.id);
  });

  // ==================================================
  // 14. INTEGRIDADE REFERENCIAL
  // ==================================================

  testWidgets('14 - Rejeita categoria incompatível com a transação', (
    tester,
  ) async {
    final incomeCategories = await categoryRepository.getCategories(
      type: TransactionType.income,
    );

    await expectLater(
      createTestTransaction(
        categoryId: incomeCategories.first.id,
        type: TransactionType.expense,
        amountInCents: 10000,
        description: 'Categoria incompatível',
      ),
      throwsA(
        predicate(
          (error) => error.toString().contains('23503'),
          'Violação de chave estrangeira PostgreSQL',
        ),
      ),
    );
  });
}
