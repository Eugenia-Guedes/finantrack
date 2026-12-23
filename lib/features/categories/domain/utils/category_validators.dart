import '../models/category_input.dart';

class CategoryValidators {
  CategoryValidators._();

  static const int maxNameLength = 50;
  static const int maxIconLength = 50;

  static final RegExp _colorPattern = RegExp(r'^#[0-9a-fA-F]{6}$');

  static final RegExp _iconPattern = RegExp(r'^[a-z][a-z0-9_]*$');

  static String? name(String? value) {
    final normalized = value?.trim() ?? '';

    if (normalized.isEmpty) {
      return 'Informe o nome da categoria.';
    }

    if (normalized.length > maxNameLength) {
      return 'O nome deve ter no máximo '
          '$maxNameLength caracteres.';
    }

    return null;
  }

  static String? icon(String? value) {
    final normalized = value?.trim() ?? '';

    if (normalized.isEmpty) {
      return 'Selecione um ícone.';
    }

    if (normalized.length > maxIconLength) {
      return 'O identificador do ícone é muito longo.';
    }

    if (!_iconPattern.hasMatch(normalized)) {
      return 'O ícone selecionado é inválido.';
    }

    return null;
  }

  static String? color(String? value) {
    final normalized = value?.trim() ?? '';

    if (normalized.isEmpty) {
      return 'Selecione uma cor.';
    }

    if (!_colorPattern.hasMatch(normalized)) {
      return 'A cor selecionada é inválida.';
    }

    return null;
  }

  static String? validateInput(CategoryInput input) {
    return name(input.name) ?? icon(input.icon) ?? color(input.color);
  }
}
