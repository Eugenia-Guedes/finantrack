import 'package:finantrack/features/categories/domain/exceptions/category_exception.dart';
import 'package:finantrack/features/categories/domain/models/category_input.dart';
import 'package:finantrack/features/categories/domain/models/financial_category.dart';
import 'package:finantrack/features/categories/domain/repositories/category_repository.dart';
import 'package:finantrack/features/categories/domain/utils/category_validators.dart';
import 'package:finantrack/features/transactions/domain/models/transaction_type.dart';

class FakeCategoryRepository implements CategoryRepository {
  final List<FinancialCategory> _categories = [];

  final Set<String> _linkedCategoryIds = {};

  String? userId = 'test-user-001';

  bool shouldFail = false;

  Object? operationError;

  Duration operationDelay = Duration.zero;

  int getCalls = 0;
  int getByIdCalls = 0;
  int createCalls = 0;
  int updateCalls = 0;
  int deleteCalls = 0;

  int _nextId = 1;

  List<FinancialCategory> get categories => List.unmodifiable(_categories);

  void seed(List<FinancialCategory> categories) {
    _categories
      ..clear()
      ..addAll(categories);

    _linkedCategoryIds.clear();
  }

  void markCategoryAsLinked(String id) {
    _linkedCategoryIds.add(id);
  }

  void unmarkCategoryAsLinked(String id) {
    _linkedCategoryIds.remove(id);
  }

  void resetCounters() {
    getCalls = 0;
    getByIdCalls = 0;
    createCalls = 0;
    updateCalls = 0;
    deleteCalls = 0;
  }

  String _requireUser() {
    final currentUserId = userId;

    if (currentUserId == null) {
      throw const CategoryException(
        CategoryErrorCode.unauthenticated,
        'Usuário não autenticado.',
      );
    }

    return currentUserId;
  }

  Future<void> _simulateOperation(String expectedUserId) async {
    if (operationDelay != Duration.zero) {
      await Future<void>.delayed(operationDelay);
    }

    if (userId != expectedUserId) {
      throw const CategoryException(
        CategoryErrorCode.sessionChanged,
        'Sua sessão foi alterada durante a operação.',
      );
    }

    if (operationError != null) {
      throw operationError!;
    }

    if (shouldFail) {
      throw Exception('Unexpected error');
    }
  }

  void _validateInput(CategoryInput input) {
    final error = CategoryValidators.validateInput(input);

    if (error != null) {
      throw CategoryException(CategoryErrorCode.invalidInput, error);
    }
  }

  int _findCategoryIndex(String id, String ownerId) {
    return _categories.indexWhere(
      (category) => category.id == id && category.userId == ownerId,
    );
  }

  void _checkDuplicate({
    required String ownerId,
    required CategoryInput input,
    String? excludedId,
  }) {
    final normalizedName = input.name.trim().toLowerCase();

    final exists = _categories.any(
      (category) =>
          category.userId == ownerId &&
          category.id != excludedId &&
          category.type == input.type &&
          category.name.trim().toLowerCase() == normalizedName,
    );

    if (exists) {
      throw const CategoryException(
        CategoryErrorCode.duplicateName,
        'Já existe uma categoria com esse nome e tipo.',
      );
    }
  }

  String _generateId() {
    String id;

    do {
      id = 'fake-category-${_nextId++}';
    } while (_categories.any((category) => category.id == id));

    return id;
  }

  @override
  Future<List<FinancialCategory>> getCategories({TransactionType? type}) async {
    getCalls++;

    final ownerId = _requireUser();

    await _simulateOperation(ownerId);

    final result = _categories.where((category) {
      if (category.userId != ownerId) {
        return false;
      }

      if (type != null && category.type != type) {
        return false;
      }

      return true;
    }).toList();

    result.sort((a, b) {
      final comparison = a.name.compareTo(b.name);

      if (comparison != 0) {
        return comparison;
      }

      return a.id.compareTo(b.id);
    });

    return List.unmodifiable(result);
  }

  @override
  Future<FinancialCategory?> getCategoryById(String id) async {
    getByIdCalls++;

    final ownerId = _requireUser();

    await _simulateOperation(ownerId);

    final index = _findCategoryIndex(id, ownerId);

    if (index == -1) {
      return null;
    }

    return _categories[index];
  }

  @override
  Future<FinancialCategory> createCategory(CategoryInput input) async {
    createCalls++;

    final ownerId = _requireUser();

    _validateInput(input);

    await _simulateOperation(ownerId);

    _checkDuplicate(ownerId: ownerId, input: input);

    final category = FinancialCategory(
      id: _generateId(),
      userId: ownerId,
      name: input.name.trim(),
      type: input.type,
      icon: input.icon.trim(),
      color: input.color.trim().toUpperCase(),
      isDefault: false,
    );

    _categories.add(category);

    return category;
  }

  @override
  Future<FinancialCategory> updateCategory(
    String id,
    CategoryInput input,
  ) async {
    updateCalls++;

    final ownerId = _requireUser();

    _validateInput(input);

    await _simulateOperation(ownerId);

    final index = _findCategoryIndex(id, ownerId);

    if (index == -1) {
      throw const CategoryException(
        CategoryErrorCode.notFound,
        'Categoria não encontrada.',
      );
    }

    final existing = _categories[index];

    if (existing.type != input.type) {
      throw const CategoryException(
        CategoryErrorCode.typeChangeNotAllowed,
        'Não é possível alterar o tipo da categoria.',
      );
    }

    _checkDuplicate(ownerId: ownerId, input: input, excludedId: id);

    final updated = FinancialCategory(
      id: existing.id,
      userId: existing.userId,
      name: input.name.trim(),
      type: existing.type,
      icon: input.icon.trim(),
      color: input.color.trim().toUpperCase(),
      isDefault: existing.isDefault,
    );

    _categories[index] = updated;

    return updated;
  }

  @override
  Future<void> deleteCategory(String id) async {
    deleteCalls++;

    final ownerId = _requireUser();

    await _simulateOperation(ownerId);

    final index = _findCategoryIndex(id, ownerId);

    if (index == -1) {
      throw const CategoryException(
        CategoryErrorCode.notFound,
        'Categoria não encontrada.',
      );
    }

    final category = _categories[index];

    if (category.isDefault) {
      throw const CategoryException(
        CategoryErrorCode.defaultCategory,
        'Categorias padrão não podem ser excluídas.',
      );
    }

    if (_linkedCategoryIds.contains(id)) {
      throw const CategoryException(
        CategoryErrorCode.categoryInUse,
        'Esta categoria está vinculada a outros registros.',
      );
    }

    _categories.removeAt(index);
  }
}
