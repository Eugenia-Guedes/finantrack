import 'package:supabase_flutter/supabase_flutter.dart';

import '../../domain/models/financial_transaction.dart';
import '../../domain/models/transaction_input.dart';
import '../../domain/models/transaction_type.dart';
import '../../domain/repositories/transaction_repository.dart';

class SupabaseTransactionRepository implements TransactionRepository {
  final SupabaseClient _client;

  SupabaseTransactionRepository(this._client);

  String get _userId {
    final user = _client.auth.currentUser;

    if (user == null || _client.auth.currentSession == null) {
      throw StateError('Usuário não autenticado.');
    }

    return user.id;
  }

  @override
  Future<List<FinancialTransaction>> getTransactions({
    TransactionType? type,
    String? categoryId,
    DateTime? startDate,
    DateTime? endDate,
    int limit = 50,
    int offset = 0,
  }) async {
    if (limit < 1 || limit > 1000) {
      throw ArgumentError('O limite deve estar entre 1 e 1000.');
    }

    if (offset < 0) {
      throw ArgumentError('O deslocamento não pode ser negativo.');
    }

    final start = startDate == null
        ? null
        : FinancialTransaction.formatDate(startDate);

    final end = endDate == null
        ? null
        : FinancialTransaction.formatDate(endDate);

    if (start != null && end != null && start.compareTo(end) > 0) {
      throw ArgumentError('A data inicial não pode ser posterior à final.');
    }

    var query = _client.from('transactions').select().eq('user_id', _userId);

    if (type != null) {
      query = query.eq('type', type.databaseValue);
    }

    if (categoryId != null) {
      query = query.eq('category_id', categoryId);
    }

    if (start != null) {
      query = query.gte('transaction_date', start);
    }

    if (end != null) {
      query = query.lte('transaction_date', end);
    }

    final response = await query
        .order('transaction_date', ascending: false)
        .order('created_at', ascending: false)
        .order('id', ascending: false)
        .range(offset, offset + limit - 1);

    return response.map(FinancialTransaction.fromJson).toList(growable: false);
  }

  @override
  Future<FinancialTransaction?> getTransactionById(String id) async {
    final response = await _client
        .from('transactions')
        .select()
        .eq('user_id', _userId)
        .eq('id', id)
        .maybeSingle();

    if (response == null) {
      return null;
    }

    return FinancialTransaction.fromJson(response);
  }

  @override
  Future<FinancialTransaction> createTransaction(TransactionInput input) async {
    final userId = _userId;

    final data = <String, dynamic>{...input.toJson(), 'user_id': userId};

    final response = await _client
        .from('transactions')
        .insert(data)
        .select()
        .single();

    return FinancialTransaction.fromJson(response);
  }

  @override
  Future<FinancialTransaction> updateTransaction(
    String id,
    TransactionInput input,
  ) async {
    final userId = _userId;

    final response = await _client
        .from('transactions')
        .update(input.toJson())
        .eq('user_id', userId)
        .eq('id', id)
        .select();

    if (response.isEmpty) {
      throw StateError('Transação não encontrada.');
    }

    return FinancialTransaction.fromJson(response.single);
  }

  @override
  Future<void> deleteTransaction(String id) async {
    final userId = _userId;

    final response = await _client
        .from('transactions')
        .delete()
        .eq('user_id', userId)
        .eq('id', id)
        .select('id');

    if (response.isEmpty) {
      throw StateError('Transação não encontrada.');
    }
  }
}
