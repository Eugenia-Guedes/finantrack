import 'package:supabase_flutter/supabase_flutter.dart';

class AuthErrorMapper {
  AuthErrorMapper._();

  static String map(Object error) {
    if (error is AuthException) {
      switch (error.code) {
        case 'invalid_credentials':
          return 'E-mail ou senha incorretos.';

        case 'email_not_confirmed':
          return 'Confirme seu e-mail antes de entrar.';

        case 'user_already_exists':
        case 'email_exists':
          return 'Já existe uma conta com este e-mail.';

        case 'weak_password':
          return 'A senha informada não é segura o suficiente.';

        case 'over_email_send_rate_limit':
        case 'over_request_rate_limit':
          return 'Muitas tentativas. Aguarde alguns instantes.';

        case 'signup_disabled':
          return 'O cadastro de novos usuários está indisponível.';

        case 'email_address_invalid':
        case 'validation_failed':
          return 'Verifique os dados informados.';

        case 'session_expired':
        case 'session_not_found':
        case 'refresh_token_not_found':
          return 'Sua sessão expirou. Entre novamente.';

        case 'same_password':
          return 'A nova senha deve ser diferente da anterior.';

        case 'otp_expired':
          return 'O link expirou. Solicite um novo e-mail.';
      }

      final message = error.message.toLowerCase();

      if (message.contains('invalid login credentials')) {
        return 'E-mail ou senha incorretos.';
      }

      if (message.contains('email not confirmed')) {
        return 'Confirme seu e-mail antes de entrar.';
      }

      if (message.contains('already registered')) {
        return 'Já existe uma conta com este e-mail.';
      }

      if (message.contains('password should be')) {
        return 'A senha não atende aos requisitos de segurança.';
      }
    }

    final message = error.toString().toLowerCase();

    if (message.contains('socketexception') ||
        message.contains('failed host lookup') ||
        message.contains('failed to fetch') ||
        message.contains('network') ||
        message.contains('timeout')) {
      return 'Não foi possível conectar ao servidor. '
          'Verifique sua conexão com a internet.';
    }

    return 'Não foi possível concluir a operação. '
        'Tente novamente.';
  }
}
