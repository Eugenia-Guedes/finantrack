import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../transactions/domain/models/transaction_type.dart';
import '../../domain/models/financial_category.dart';
import '../../domain/repositories/category_repository.dart';

class SupabaseCategoryRepository implements CategoryRepository {
  final SupabaseClient _client;

  SupabaseCategoryRepository(this._client);

  String get _userId {
    final user = _client.auth.currentUser;

    if (user == null || _client.auth.currentSession == null) {
      throw StateError('Usuário não autenticado.');
    }

    return user.id;
  }

  @override
  Future<List<FinancialCategory>> getCategories({TransactionType? type}) async {
    var query = _client.from('categories').select().eq('user_id', _userId);

    if (type != null) {
      query = query.eq('type', type.databaseValue);
    }

    final response = await query.order('name', ascending: true);

    return response.map(FinancialCategory.fromJson).toList(growable: false);
  }

  @override
  Future<FinancialCategory?> getCategoryById(String id) async {
    final response = await _client
        .from('categories')
        .select()
        .eq('user_id', _userId)
        .eq('id', id)
        .maybeSingle();

    if (response == null) {
      return null;
    }

    return FinancialCategory.fromJson(response);
  }
}
