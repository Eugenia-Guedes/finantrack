import 'package:flutter_test/flutter_test.dart';

import 'package:finantrack/features/auth/domain/utils/auth_validators.dart';

void main() {
  group('Validação do nome', () {
    test('Aceita nome válido', () {
      expect(AuthValidators.fullName('Maria Silva'), isNull);
    });

    test('Rejeita nome vazio', () {
      expect(AuthValidators.fullName(''), isNotNull);
    });

    test('Rejeita nome muito curto', () {
      expect(AuthValidators.fullName('Al'), isNotNull);
    });

    test('Rejeita nome com mais de 100 caracteres', () {
      final name = List.filled(101, 'A').join();

      expect(AuthValidators.fullName(name), isNotNull);
    });
  });

  group('Validação do e-mail', () {
    test('Aceita e-mail válido', () {
      expect(AuthValidators.email('maria@example.com'), isNull);
    });

    test('Rejeita e-mail vazio', () {
      expect(AuthValidators.email(''), isNotNull);
    });

    test('Rejeita e-mail sem arroba', () {
      expect(AuthValidators.email('mariaexample.com'), isNotNull);
    });

    test('Rejeita e-mail sem domínio válido', () {
      expect(AuthValidators.email('maria@example'), isNotNull);
    });

    test('Aceita e-mail com espaços nas extremidades', () {
      expect(AuthValidators.email('  maria@example.com  '), isNull);
    });
  });

  group('Validação da senha de login', () {
    test('Aceita senha preenchida', () {
      expect(AuthValidators.loginPassword('senha123'), isNull);
    });

    test('Rejeita senha vazia', () {
      expect(AuthValidators.loginPassword(''), isNotNull);
    });
  });

  group('Validação da nova senha', () {
    test('Aceita senha com todos os requisitos', () {
      expect(AuthValidators.password('FinanTrack@123'), isNull);
    });

    test('Rejeita senha vazia', () {
      expect(AuthValidators.password(''), isNotNull);
    });

    test('Rejeita senha curta', () {
      expect(AuthValidators.password('Ab1@'), isNotNull);
    });

    test('Rejeita senha sem letra maiúscula', () {
      expect(AuthValidators.password('finantrack@123'), isNotNull);
    });

    test('Rejeita senha sem letra minúscula', () {
      expect(AuthValidators.password('FINANTRACK@123'), isNotNull);
    });

    test('Rejeita senha sem número', () {
      expect(AuthValidators.password('FinanTrack@'), isNotNull);
    });

    test('Rejeita senha sem caractere especial', () {
      expect(AuthValidators.password('FinanTrack123'), isNotNull);
    });
  });

  group('Confirmação de senha', () {
    test('Aceita senhas iguais', () {
      expect(
        AuthValidators.confirmPassword('FinanTrack@123', 'FinanTrack@123'),
        isNull,
      );
    });

    test('Rejeita senhas diferentes', () {
      expect(
        AuthValidators.confirmPassword('Senha@123', 'Outra@123'),
        isNotNull,
      );
    });

    test('Rejeita confirmação vazia', () {
      expect(AuthValidators.confirmPassword('', 'FinanTrack@123'), isNotNull);
    });
  });
}
