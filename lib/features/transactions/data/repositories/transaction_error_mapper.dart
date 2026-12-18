import 'package:supabase_flutter/supabase_flutter.dart';

class TransactionErrorMapper {
  TransactionErrorMapper._();

  static String map(Object error) {
    if (error is PostgrestException) {
      switch (error.code) {
        case '23502':
          return 'Preencha todos os campos obrigatórios.';

        case '23503':
          return 'A categoria selecionada não está '
              'disponível ou é incompatível '
              'com a transação.';

        case '23505':
          return 'Já existe um registro com '
              'essas informações.';

        case '23514':
          return 'Os dados informados não atendem '
              'às regras da transação.';

        case '22003':
          return 'O valor informado excede '
              'o limite permitido.';

        case '22P02':
          return 'Um dos dados informados é inválido.';

        case '42501':
          return 'Você não possui permissão '
              'para realizar esta operação.';

        case 'PGRST116':
          return 'Não foi possível localizar '
              'o registro solicitado.';

        case 'PGRST301':
        case 'PGRST303':
          return 'Sua sessão expirou. '
              'Entre novamente na sua conta.';

        default:
          return 'Não foi possível concluir '
              'a operação financeira.';
      }
    }

    if (error is AuthException) {
      return 'Não foi possível validar sua sessão. '
          'Entre novamente na sua conta.';
    }

    if (error is StateError) {
      final message = error.message.toString();

      if (message == 'Usuário não autenticado.') {
        return 'Entre na sua conta para continuar.';
      }

      if (message == 'Transação não encontrada.') {
        return 'A transação não foi encontrada.';
      }
    }

    if (error is ArgumentError) {
      return 'Os parâmetros informados são inválidos.';
    }

    final message = error.toString().toLowerCase();

    if (message.contains('timeout') ||
        message.contains('timed out') ||
        message.contains('socketexception') ||
        message.contains('failed to fetch') ||
        message.contains('connection refused') ||
        message.contains('network')) {
      return 'Verifique sua conexão com a internet '
          'e tente novamente.';
    }

    return 'Ocorreu um erro inesperado. '
        'Tente novamente.';
  }
}
