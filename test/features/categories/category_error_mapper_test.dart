import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:finantrack/features/categories/data/repositories/category_error_mapper.dart';
import 'package:finantrack/features/categories/domain/exceptions/category_exception.dart';

void main() {
  group('CategoryErrorMapper - Domain exceptions', () {
    test('maps unauthenticated error', () {
      const error = CategoryException(
        CategoryErrorCode.unauthenticated,
        'Technical message',
      );

      expect(
        CategoryErrorMapper.map(error),
        'Entre na sua conta para continuar.',
      );
    });

    test('maps category not found', () {
      const error = CategoryException(
        CategoryErrorCode.notFound,
        'Technical message',
      );

      expect(CategoryErrorMapper.map(error), 'A categoria não foi encontrada.');
    });

    test('maps default category protection', () {
      const error = CategoryException(
        CategoryErrorCode.defaultCategory,
        'Technical message',
      );

      expect(
        CategoryErrorMapper.map(error),
        'Categorias padrão não podem ser excluídas.',
      );
    });

    test('maps type change protection', () {
      const error = CategoryException(
        CategoryErrorCode.typeChangeNotAllowed,
        'Technical message',
      );

      expect(
        CategoryErrorMapper.map(error),
        'Não é possível alterar o tipo da categoria.',
      );
    });

    test('maps duplicate category name', () {
      const error = CategoryException(
        CategoryErrorCode.duplicateName,
        'Technical message',
      );

      expect(
        CategoryErrorMapper.map(error),
        'Já existe uma categoria com esse nome e tipo.',
      );
    });

    test('maps category in use', () {
      const error = CategoryException(
        CategoryErrorCode.categoryInUse,
        'Technical message',
      );

      expect(
        CategoryErrorMapper.map(error),
        'Esta categoria está vinculada a transações, '
        'orçamentos ou recorrências e não pode ser excluída.',
      );
    });

    test('preserves input validation message', () {
      const error = CategoryException(
        CategoryErrorCode.invalidInput,
        'Informe o nome da categoria.',
      );

      expect(CategoryErrorMapper.map(error), 'Informe o nome da categoria.');
    });

    test('maps session change', () {
      const error = CategoryException(
        CategoryErrorCode.sessionChanged,
        'Technical message',
      );

      expect(
        CategoryErrorMapper.map(error),
        'Sua sessão foi alterada. Tente novamente.',
      );
    });
  });

  group('CategoryErrorMapper - PostgreSQL errors', () {
    test('maps unique violation 23505', () {
      const error = PostgrestException(
        message: 'Unique violation',
        code: '23505',
      );

      expect(
        CategoryErrorMapper.map(error),
        'Já existe uma categoria com esse nome e tipo.',
      );
    });

    test('maps foreign key violation 23503', () {
      const error = PostgrestException(
        message: 'Foreign key violation',
        code: '23503',
      );

      expect(
        CategoryErrorMapper.map(error),
        'Esta categoria está vinculada a outros '
        'registros e não pode ser excluída.',
      );
    });

    final validationCodes = ['23502', '23514', '22001', '22P02'];

    for (final code in validationCodes) {
      test('maps validation error $code', () {
        final error = PostgrestException(
          message: 'Validation error',
          code: code,
        );

        expect(
          CategoryErrorMapper.map(error),
          'Os dados da categoria são inválidos.',
        );
      });
    }

    test('maps insufficient privilege 42501', () {
      const error = PostgrestException(
        message: 'Permission denied',
        code: '42501',
      );

      expect(
        CategoryErrorMapper.map(error),
        'Você não tem permissão para realizar '
        'esta operação.',
      );
    });

    test('maps missing record PGRST116', () {
      const error = PostgrestException(
        message: 'Record not found',
        code: 'PGRST116',
      );

      expect(CategoryErrorMapper.map(error), 'A categoria não foi encontrada.');
    });

    for (final code in ['PGRST301', 'PGRST303']) {
      test('maps invalid session $code', () {
        final error = PostgrestException(
          message: 'Invalid session',
          code: code,
        );

        expect(
          CategoryErrorMapper.map(error),
          'Sua sessão expirou. Entre novamente.',
        );
      });
    }

    test('maps unknown database error', () {
      const error = PostgrestException(
        message: 'Internal database error',
        code: '99999',
      );

      expect(
        CategoryErrorMapper.map(error),
        'Ocorreu um erro inesperado. Tente novamente.',
      );
    });
  });

  group('CategoryErrorMapper - Authentication', () {
    test('maps authentication exception', () {
      const error = AuthException('Invalid session');

      expect(
        CategoryErrorMapper.map(error),
        'Não foi possível validar sua sessão. '
        'Entre novamente.',
      );
    });
  });

  group('CategoryErrorMapper - Network errors', () {
    const networkErrors = [
      'SocketException: Connection failed',
      'Failed to fetch',
      'Network error',
      'Connection refused',
      'Request timeout',
      'ClientException: Connection failed',
    ];

    for (final message in networkErrors) {
      test('maps $message', () {
        expect(
          CategoryErrorMapper.map(Exception(message)),
          'Não foi possível conectar ao servidor. '
          'Verifique sua conexão e tente novamente.',
        );
      });
    }
  });

  group('CategoryErrorMapper - Generic errors', () {
    test('maps argument error', () {
      expect(
        CategoryErrorMapper.map(ArgumentError('Invalid argument')),
        'Os dados informados são inválidos.',
      );
    });

    test('maps unexpected exception', () {
      expect(
        CategoryErrorMapper.map(Exception('Unexpected error')),
        'Ocorreu um erro inesperado. Tente novamente.',
      );
    });

    test('maps unexpected state error', () {
      expect(
        CategoryErrorMapper.map(StateError('Unexpected state')),
        'Ocorreu um erro inesperado. Tente novamente.',
      );
    });

    test('does not expose sensitive technical details', () {
      final result = CategoryErrorMapper.map(
        Exception('Internal database details and private information'),
      );

      expect(result, isNot(contains('private information')));

      expect(result, 'Ocorreu um erro inesperado. Tente novamente.');
    });
  });
}
