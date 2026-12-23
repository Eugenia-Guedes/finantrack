enum CategoryErrorCode {
  unauthenticated,
  notFound,
  defaultCategory,
  typeChangeNotAllowed,
  duplicateName,
  categoryInUse,
  invalidInput,
  sessionChanged,
}

class CategoryException implements Exception {
  final CategoryErrorCode code;
  final String message;

  const CategoryException(this.code, this.message);

  @override
  String toString() => message;
}
