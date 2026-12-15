import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import 'package:finantrack/core/services/supabase_service.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  const email = String.fromEnvironment('TEST_USER_EMAIL');
  const password = String.fromEnvironment('TEST_USER_PASSWORD');

  const email2 = String.fromEnvironment('TEST_USER_2_EMAIL');
  const password2 = String.fromEnvironment('TEST_USER_2_PASSWORD');

  setUpAll(() async {
    if (email.isEmpty ||
        password.isEmpty ||
        email2.isEmpty ||
        password2.isEmpty) {
      throw StateError('Credenciais de teste não configuradas.');
    }

    await SupabaseService.initialize();
  });

  tearDownAll(() async {
    if (SupabaseService.isAuthenticated) {
      await SupabaseService.auth.signOut();
    }
  });

  testWidgets('Integração completa com Supabase e PostgreSQL', (tester) async {
    final client = SupabaseService.client;

    // 1. Autenticar o segundo usuário

    final secondResponse = await SupabaseService.auth.signInWithPassword(
      email: email2,
      password: password2,
    );

    expect(secondResponse.user, isNotNull);

    final secondUserId = secondResponse.user!.id;

    await SupabaseService.auth.signOut();

    // 2. Autenticar o primeiro usuário

    final response = await SupabaseService.auth.signInWithPassword(
      email: email,
      password: password,
    );

    expect(response.user, isNotNull);
    expect(response.session, isNotNull);
    expect(SupabaseService.isAuthenticated, isTrue);

    final userId = response.user!.id;

    expect(userId, isNot(secondUserId));

    // 3. Consultar o perfil

    final profile = await client
        .from('profiles')
        .select()
        .eq('id', userId)
        .single();

    expect(profile['id'], userId);
    expect(profile['currency'], 'BRL');

    // 4. Consultar categorias

    final categories = await client
        .from('categories')
        .select()
        .eq('user_id', userId);

    expect(categories.length, 18);

    final incomeCategories = categories
        .where((item) => item['type'] == 'income')
        .toList();

    final expenseCategories = categories
        .where((item) => item['type'] == 'expense')
        .toList();

    expect(incomeCategories.length, 6);
    expect(expenseCategories.length, 12);

    // 5. Validar isolamento entre usuários

    final otherProfiles = await client
        .from('profiles')
        .select()
        .eq('id', secondUserId);

    expect(otherProfiles, isEmpty);

    final otherCategories = await client
        .from('categories')
        .select()
        .eq('user_id', secondUserId);

    expect(otherCategories, isEmpty);

    // 6. Selecionar categoria de despesa

    final category = expenseCategories.firstWhere(
      (item) => item['name'] == 'Alimentação',
    );

    final categoryId = category['id'];

    String? transactionId;

    try {
      // 7. Inserir uma transação

      final transaction = await client
          .from('transactions')
          .insert({
            'user_id': userId,
            'category_id': categoryId,
            'description': 'Teste de integração Flutter',
            'amount': 125.50,
            'type': 'expense',
          })
          .select()
          .single();

      transactionId = transaction['id'] as String;

      expect(transactionId, isNotEmpty);
      expect(transaction['user_id'], userId);
      expect(transaction['amount'], 125.50);

      // 8. Consultar a transação

      final savedTransaction = await client
          .from('transactions')
          .select()
          .eq('id', transactionId)
          .single();

      expect(savedTransaction['description'], 'Teste de integração Flutter');

      // 9. Atualizar a transação

      final updatedTransaction = await client
          .from('transactions')
          .update({'amount': 150.75})
          .eq('id', transactionId)
          .select()
          .single();

      expect(updatedTransaction['amount'], 150.75);

      // 10. Excluir a transação

      await client.from('transactions').delete().eq('id', transactionId);

      final deletedTransaction = await client
          .from('transactions')
          .select()
          .eq('id', transactionId);

      expect(deletedTransaction, isEmpty);
    } finally {
      // Garantir limpeza mesmo se uma validação falhar

      if (transactionId != null) {
        await client.from('transactions').delete().eq('id', transactionId);
      }
    }

    // 11. Encerrar sessão

    await SupabaseService.auth.signOut();

    expect(SupabaseService.currentUser, isNull);
    expect(SupabaseService.currentSession, isNull);
    expect(SupabaseService.isAuthenticated, isFalse);
  });
}
