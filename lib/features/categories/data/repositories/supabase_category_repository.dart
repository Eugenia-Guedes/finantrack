import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../transactions/domain/models/transaction_type.dart';
import '../../domain/exceptions/category_exception.dart';
import '../../domain/models/category_input.dart';
import '../../domain/models/financial_category.dart';
import '../../domain/repositories/category_repository.dart';
import '../../domain/utils/category_validators.dart';

class SupabaseCategoryRepository implements CategoryRepository {
  final SupabaseClient _client;

  SupabaseCategoryRepository(this._client);

  String get _userId {
    final user = _client.auth.currentUser;

    if (user == null || _client.auth.currentSession == null) {
      throw const CategoryException(
        CategoryErrorCode.unauthenticated,
        'Usuário não autenticado.',
      );
    }

    return user.id;
  }

  void _ensureSameUser(String expectedUserId) {
    final currentUser = _client.auth.currentUser;
    final currentSession = _client.auth.currentSession;

    if (currentUser?.id != expectedUserId || currentSession == null) {
      throw const CategoryException(
        CategoryErrorCode.sessionChanged,
        'Sua sessão foi alterada durante a operação.',
      );
    }
  }

  void _validateInput(CategoryInput input) {
    final error = CategoryValidators.validateInput(input);

    if (error != null) {
      throw CategoryException(CategoryErrorCode.invalidInput, error);
    }
  }

  Future<FinancialCategory?> _findCategory(String id, String userId) async {
    _ensureSameUser(userId);

    final response = await _client
        .from('categories')
        .select()
        .eq('user_id', userId)
        .eq('id', id)
        .maybeSingle();

    _ensureSameUser(userId);

    if (response == null) {
      return null;
    }

    return FinancialCategory.fromJson(response);
  }

  Future<FinancialCategory> _requireCategory(String id, String userId) async {
    final category = await _findCategory(id, userId);

    if (category == null) {
      throw const CategoryException(
        CategoryErrorCode.notFound,
        'Categoria não encontrada.',
      );
    }

    return category;
  }

  CategoryException? _mapDatabaseError(PostgrestException error) {
    switch (error.code) {
      case '23505':
        return const CategoryException(
          CategoryErrorCode.duplicateName,
          'Já existe uma categoria com esse nome e tipo.',
        );

      case '23503':
        return const CategoryException(
          CategoryErrorCode.categoryInUse,
          'Esta categoria está vinculada a outros registros.',
        );

      case '23514':
      case '23502':
      case '22001':
      case '22P02':
        return const CategoryException(
          CategoryErrorCode.invalidInput,
          'Os dados da categoria são inválidos.',
        );

      default:
        return null;
    }
  }

  @override
  Future<List<FinancialCategory>> getCategories({TransactionType? type}) async {
    final userId = _userId;

    var query = _client.from('categories').select().eq('user_id', userId);

    if (type != null) {
      query = query.eq('type', type.databaseValue);
    }

    final response = await query
        .order('name', ascending: true)
        .order('id', ascending: true);

    _ensureSameUser(userId);

    return response.map(FinancialCategory.fromJson).toList(growable: false);
  }

  @override
  Future<FinancialCategory?> getCategoryById(String id) async {
    final userId = _userId;

    return _findCategory(id, userId);
  }

  @override
  Future<FinancialCategory> createCategory(CategoryInput input) async {
    final userId = _userId;

    _validateInput(input);

    final data = <String, dynamic>{...input.toInsertJson(), 'user_id': userId};

    try {
      _ensureSameUser(userId);

      final response = await _client
          .from('categories')
          .insert(data)
          .select()
          .single();

      _ensureSameUser(userId);

      return FinancialCategory.fromJson(response);
    } on PostgrestException catch (error) {
      final mapped = _mapDatabaseError(error);

      if (mapped != null) {
        throw mapped;
      }

      rethrow;
    }
  }

  @override
  Future<FinancialCategory> updateCategory(
    String id,
    CategoryInput input,
  ) async {
    final userId = _userId;

    _validateInput(input);

    final category = await _requireCategory(id, userId);

    if (category.type != input.type) {
      throw const CategoryException(
        CategoryErrorCode.typeChangeNotAllowed,
        'Não é possível alterar o tipo da categoria.',
      );
    }

    try {
      _ensureSameUser(userId);

      final response = await _client
          .from('categories')
          .update(input.toUpdateJson())
          .eq('user_id', userId)
          .eq('id', id)
          .eq('type', category.type.databaseValue)
          .select();

      _ensureSameUser(userId);

      if (response.isEmpty) {
        throw const CategoryException(
          CategoryErrorCode.notFound,
          'Categoria não encontrada.',
        );
      }

      return FinancialCategory.fromJson(response.single);
    } on PostgrestException catch (error) {
      final mapped = _mapDatabaseError(error);

      if (mapped != null) {
        throw mapped;
      }

      rethrow;
    }
  }

  @override
  Future<void> deleteCategory(String id) async {
    final userId = _userId;

    final category = await _requireCategory(id, userId);

    if (category.isDefault) {
      throw const CategoryException(
        CategoryErrorCode.defaultCategory,
        'Categorias padrão não podem ser excluídas.',
      );
    }

    try {
      _ensureSameUser(userId);

      final response = await _client
          .from('categories')
          .delete()
          .eq('user_id', userId)
          .eq('id', id)
          .eq('is_default', false)
          .select('id');

      _ensureSameUser(userId);

      if (response.isEmpty) {
        throw const CategoryException(
          CategoryErrorCode.notFound,
          'Categoria não encontrada ou protegida.',
        );
      }
    } on PostgrestException catch (error) {
      final mapped = _mapDatabaseError(error);

      if (mapped != null) {
        throw mapped;
      }

      rethrow;
    }
  }
}
