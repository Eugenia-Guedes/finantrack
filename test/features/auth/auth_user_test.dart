import 'package:flutter_test/flutter_test.dart';

import 'package:finantrack/features/auth/domain/models/auth_user.dart';

void main() {
  group('AuthUser', () {
    const user = AuthUser(
      id: 'user-001',
      email: 'maria@example.com',
      fullName: 'Maria Silva',
      isEmailVerified: true,
    );

    test('Armazena corretamente os dados do usuário', () {
      expect(user.id, 'user-001');
      expect(user.email, 'maria@example.com');
      expect(user.fullName, 'Maria Silva');
      expect(user.isEmailVerified, isTrue);
      expect(user.avatarUrl, isNull);
    });

    test('Retorna o nome completo para exibição', () {
      expect(user.displayName, 'Maria Silva');
    });

    test('Retorna as iniciais do nome', () {
      expect(user.initials, 'MS');
    });

    test('Utiliza o e-mail quando não existe nome', () {
      const userWithoutName = AuthUser(
        id: 'user-002',
        email: 'joao@example.com',
        fullName: '',
        isEmailVerified: false,
      );

      expect(userWithoutName.displayName, 'joao');
    });

    test('Retorna inicial quando existe apenas um nome', () {
      const singleNameUser = AuthUser(
        id: 'user-003',
        email: 'ana@example.com',
        fullName: 'Ana',
        isEmailVerified: true,
      );

      expect(singleNameUser.initials, 'A');
    });

    test('Utiliza primeiro e último nome nas iniciais', () {
      const multipleNamesUser = AuthUser(
        id: 'user-004',
        email: 'maria@example.com',
        fullName: 'Maria de Souza Silva',
        isEmailVerified: true,
      );

      expect(multipleNamesUser.initials, 'MS');
    });

    test('Remove espaços extras do nome', () {
      const spacedNameUser = AuthUser(
        id: 'user-005',
        email: 'ana@example.com',
        fullName: '  Ana   Silva  ',
        isEmailVerified: true,
      );

      expect(spacedNameUser.displayName, 'Ana   Silva');
      expect(spacedNameUser.initials, 'AS');
    });

    test('Retorna nome padrão quando os dados estão vazios', () {
      const emptyUser = AuthUser(
        id: 'user-006',
        email: '',
        fullName: '',
        isEmailVerified: false,
      );

      expect(emptyUser.displayName, 'Usuário');
      expect(emptyUser.initials, 'U');
    });

    test('Usuários com os mesmos dados são iguais', () {
      const anotherUser = AuthUser(
        id: 'user-001',
        email: 'maria@example.com',
        fullName: 'Maria Silva',
        isEmailVerified: true,
      );

      expect(user, anotherUser);
      expect(user.hashCode, anotherUser.hashCode);
    });

    test('Usuários com dados diferentes não são iguais', () {
      const anotherUser = AuthUser(
        id: 'user-007',
        email: 'pedro@example.com',
        fullName: 'Pedro Silva',
        isEmailVerified: false,
      );

      expect(user, isNot(anotherUser));
    });
  });
}
