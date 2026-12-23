import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../auth/presentation/providers/auth_provider.dart';
import '../../data/repositories/category_error_mapper.dart';
import '../../domain/exceptions/category_exception.dart';
import '../../domain/models/category_input.dart';
import '../../domain/utils/category_validators.dart';
import 'category_provider.dart';

final categoryControllerProvider =
    NotifierProvider<CategoryController, AsyncValue<void>>(
      CategoryController.new,
    );

class CategoryController extends Notifier<AsyncValue<void>> {
  int _operationVersion = 0;

  @override
  AsyncValue<void> build() {
    ref.watch(currentUserProvider.select((user) => user?.id));

    _operationVersion++;

    return const AsyncData(null);
  }

  Future<bool> createCategory(CategoryInput input) {
    return _execute(() async {
      _validateInput(input);

      final repository = ref.read(categoryRepositoryProvider);

      await repository.createCategory(input);
    });
  }

  Future<bool> updateCategory(String id, CategoryInput input) {
    return _execute(() async {
      _validateId(id);
      _validateInput(input);

      final repository = ref.read(categoryRepositoryProvider);

      await repository.updateCategory(id, input);
    });
  }

  Future<bool> deleteCategory(String id) {
    return _execute(() async {
      _validateId(id);

      final repository = ref.read(categoryRepositoryProvider);

      await repository.deleteCategory(id);
    });
  }

  void _validateInput(CategoryInput input) {
    final error = CategoryValidators.validateInput(input);

    if (error != null) {
      throw CategoryException(CategoryErrorCode.invalidInput, error);
    }
  }

  void _validateId(String id) {
    if (id.trim().isEmpty) {
      throw const CategoryException(
        CategoryErrorCode.notFound,
        'Categoria não encontrada.',
      );
    }
  }

  bool _isOperationCurrent({required int version, required String userId}) {
    if (!ref.mounted) {
      return false;
    }

    if (_operationVersion != version) {
      return false;
    }

    final currentUserId = ref.read(currentUserProvider)?.id;

    return currentUserId == userId;
  }

  Future<bool> _execute(Future<void> Function() operation) async {
    if (state.isLoading) {
      return false;
    }

    final userId = ref.read(currentUserProvider)?.id;

    if (userId == null) {
      state = AsyncError(
        CategoryErrorMapper.map(
          const CategoryException(
            CategoryErrorCode.unauthenticated,
            'Usuário não autenticado.',
          ),
        ),
        StackTrace.current,
      );

      return false;
    }

    final version = ++_operationVersion;

    state = const AsyncLoading();

    try {
      await operation();

      if (!_isOperationCurrent(version: version, userId: userId)) {
        return false;
      }

      ref.invalidate(categoriesProvider);

      state = const AsyncData(null);

      return true;
    } catch (error, stackTrace) {
      if (!_isOperationCurrent(version: version, userId: userId)) {
        return false;
      }

      state = AsyncError(CategoryErrorMapper.map(error), stackTrace);

      return false;
    }
  }

  void clearError() {
    if (!state.isLoading) {
      state = const AsyncData(null);
    }
  }
}
