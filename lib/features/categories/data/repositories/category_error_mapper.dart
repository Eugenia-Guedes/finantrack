import 'package:supabase_flutter/supabase_flutter.dart';

import '../../domain/exceptions/category_exception.dart';

class CategoryErrorMapper {
  CategoryErrorMapper._();

  static String map(Object error) {
    if (error is CategoryException) {
      switch (error.code) {
        case CategoryErrorCode.unauthenticated:
          return 'Entre na sua conta para continuar.';

        case CategoryErrorCode.notFound:
          return 'A categoria não foi encontrada.';

        case CategoryErrorCode.defaultCategory:
          return 'Categorias padrão não podem ser excluídas.';

        case CategoryErrorCode.typeChangeNotAllowed:
          return 'Não é possível alterar o tipo da categoria.';

        case CategoryErrorCode.duplicateName:
          return 'Já existe uma categoria com esse nome e tipo.';

        case CategoryErrorCode.categoryInUse:
          return 'Esta categoria está vinculada a transações, '
              'orçamentos ou recorrências e não pode ser excluída.';

        case CategoryErrorCode.invalidInput:
          return error.message;

        case CategoryErrorCode.sessionChanged:
          return 'Sua sessão foi alterada. Tente novamente.';
      }
    }

    if (error is PostgrestException) {
      switch (error.code) {
        case '23505':
          return 'Já existe uma categoria com esse nome e tipo.';

        case '23503':
          return 'Esta categoria está vinculada a outros '
              'registros e não pode ser excluída.';

        case '23502':
        case '23514':
        case '22001':
        case '22P02':
          return 'Os dados da categoria são inválidos.';

        case '42501':
          return 'Você não tem permissão para realizar '
              'esta operação.';

        case 'PGRST116':
          return 'A categoria não foi encontrada.';

        case 'PGRST301':
        case 'PGRST303':
          return 'Sua sessão expirou. Entre novamente.';
      }
    }

    if (error is AuthException) {
      return 'Não foi possível validar sua sessão. '
          'Entre novamente.';
    }

    if (error is ArgumentError) {
      return 'Os dados informados são inválidos.';
    }

    final message = error.toString().toLowerCase();

    if (message.contains('socketexception') ||
        message.contains('failed to fetch') ||
        message.contains('network') ||
        message.contains('connection refused') ||
        message.contains('timeout') ||
        message.contains('clientexception')) {
      return 'Não foi possível conectar ao servidor. '
          'Verifique sua conexão e tente novamente.';
    }

    return 'Ocorreu um erro inesperado. Tente novamente.';
  }
}
