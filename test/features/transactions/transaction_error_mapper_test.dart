import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:finantrack/features/transactions/data/repositories/transaction_error_mapper.dart';

void main() {
  group('TransactionErrorMapper', () {
    test('Trata campos obrigatórios ausentes', () {
      final error = PostgrestException(
        message: 'Not null violation',
        code: '23502',
      );

      expect(
        TransactionErrorMapper.map(error),
        'Preencha todos os campos obrigatórios.',
      );
    });

    test('Trata categoria incompatível', () {
      final error = PostgrestException(
        message: 'Foreign key violation',
        code: '23503',
      );

      expect(
        TransactionErrorMapper.map(error),
        contains('categoria selecionada'),
      );
    });

    test('Trata registros duplicados', () {
      final error = PostgrestException(
        message: 'Unique violation',
        code: '23505',
      );

      expect(TransactionErrorMapper.map(error), contains('Já existe'));
    });

    test('Trata violação de regras do banco', () {
      final error = PostgrestException(
        message: 'Check violation',
        code: '23514',
      );

      expect(
        TransactionErrorMapper.map(error),
        contains('regras da transação'),
      );
    });

    test('Trata valores acima do limite', () {
      final error = PostgrestException(
        message: 'Numeric value out of range',
        code: '22003',
      );

      expect(TransactionErrorMapper.map(error), contains('limite permitido'));
    });

    test('Trata dados inválidos', () {
      final error = PostgrestException(
        message: 'Invalid input syntax',
        code: '22P02',
      );

      expect(TransactionErrorMapper.map(error), contains('inválido'));
    });

    test('Trata falta de permissão', () {
      final error = PostgrestException(
        message: 'Permission denied',
        code: '42501',
      );

      expect(TransactionErrorMapper.map(error), contains('permissão'));
    });

    test('Trata registro não encontrado', () {
      final error = PostgrestException(
        message: 'No rows returned',
        code: 'PGRST116',
      );

      expect(TransactionErrorMapper.map(error), contains('localizar'));
    });

    test('Trata sessão expirada', () {
      final error = PostgrestException(
        message: 'JWT expired',
        code: 'PGRST301',
      );

      expect(TransactionErrorMapper.map(error), contains('sessão expirou'));
    });

    test('Trata usuário não autenticado', () {
      final error = StateError('Usuário não autenticado.');

      expect(
        TransactionErrorMapper.map(error),
        'Entre na sua conta para continuar.',
      );
    });

    test('Trata transação inexistente', () {
      final error = StateError('Transação não encontrada.');

      expect(
        TransactionErrorMapper.map(error),
        'A transação não foi encontrada.',
      );
    });

    test('Trata erro de autenticação', () {
      final error = AuthException('Invalid session');

      expect(TransactionErrorMapper.map(error), contains('validar sua sessão'));
    });

    test('Trata parâmetros inválidos', () {
      final error = ArgumentError('Invalid limit');

      expect(
        TransactionErrorMapper.map(error),
        'Os parâmetros informados são inválidos.',
      );
    });

    test('Trata falha de conexão', () {
      final error = Exception('Failed to fetch');

      expect(
        TransactionErrorMapper.map(error),
        contains('conexão com a internet'),
      );
    });

    test('Trata timeout', () {
      final error = Exception('Connection timeout');

      expect(
        TransactionErrorMapper.map(error),
        contains('conexão com a internet'),
      );
    });

    test('Trata erro desconhecido do PostgreSQL', () {
      final error = PostgrestException(message: 'Unknown error', code: '99999');

      expect(
        TransactionErrorMapper.map(error),
        contains('operação financeira'),
      );
    });

    test('Trata erro inesperado', () {
      final error = Exception('Unexpected error');

      expect(
        TransactionErrorMapper.map(error),
        'Ocorreu um erro inesperado. Tente novamente.',
      );
    });
  });
}
