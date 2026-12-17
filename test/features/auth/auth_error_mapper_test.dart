import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:finantrack/features/auth/data/repositories/auth_error_mapper.dart';

void main() {
  group('AuthErrorMapper', () {
    test('Traduz erro de credenciais inválidas', () {
      final error = AuthException(
        'Invalid login credentials',
        code: 'invalid_credentials',
      );

      expect(AuthErrorMapper.map(error), 'E-mail ou senha incorretos.');
    });

    test('Traduz erro de e-mail não confirmado', () {
      final error = AuthException(
        'Email not confirmed',
        code: 'email_not_confirmed',
      );

      expect(
        AuthErrorMapper.map(error),
        'Confirme seu e-mail antes de entrar.',
      );
    });

    test('Traduz erro de usuário existente', () {
      final error = AuthException(
        'User already registered',
        code: 'user_already_exists',
      );

      expect(
        AuthErrorMapper.map(error),
        'Já existe uma conta com este e-mail.',
      );
    });

    test('Traduz erro de senha fraca', () {
      final error = AuthException('Weak password', code: 'weak_password');

      expect(
        AuthErrorMapper.map(error),
        'A senha informada não é segura o suficiente.',
      );
    });

    test('Traduz limite de tentativas', () {
      final error = AuthException(
        'Rate limit exceeded',
        code: 'over_request_rate_limit',
      );

      expect(
        AuthErrorMapper.map(error),
        'Muitas tentativas. Aguarde alguns instantes.',
      );
    });

    test('Traduz sessão expirada', () {
      final error = AuthException('Session expired', code: 'session_expired');

      expect(
        AuthErrorMapper.map(error),
        'Sua sessão expirou. Entre novamente.',
      );
    });

    test('Traduz erro de conexão', () {
      final error = Exception('Failed host lookup');

      expect(
        AuthErrorMapper.map(error),
        'Não foi possível conectar ao servidor. '
        'Verifique sua conexão com a internet.',
      );
    });

    test('Apresenta mensagem genérica para erro desconhecido', () {
      final error = Exception('Unknown error');

      expect(
        AuthErrorMapper.map(error),
        'Não foi possível concluir a operação. '
        'Tente novamente.',
      );
    });
  });
}
