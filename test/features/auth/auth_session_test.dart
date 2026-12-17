import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:finantrack/features/auth/presentation/providers/auth_provider.dart';
import 'package:finantrack/features/auth/presentation/providers/auth_session_provider.dart';

import 'fakes/fake_auth_repository.dart';

void main() {
  late FakeAuthRepository repository;
  late ProviderContainer container;

  setUp(() {
    repository = FakeAuthRepository();

    container = ProviderContainer(
      overrides: [authRepositoryProvider.overrideWithValue(repository)],
    );
  });

  tearDown(() async {
    container.dispose();
    await repository.dispose();
  });

  Future<void> initializeSession() async {
    container.listen(
      authStateProvider,
      (previous, next) {},
      fireImmediately: true,
    );

    await container.read(authStateProvider.future);
  }

  group('Gerenciamento da sessão', () {
    test('Inicia verificando a sessão', () {
      final status = container.read(authSessionStatusProvider);

      expect(status, AuthSessionStatus.loading);
    });

    test('Identifica usuário não autenticado', () async {
      await initializeSession();

      expect(
        container.read(authSessionStatusProvider),
        AuthSessionStatus.unauthenticated,
      );
    });

    test('Identifica sessão autenticada', () async {
      await repository.signIn(
        email: 'teste@example.com',
        password: 'Senha@123',
      );

      await initializeSession();

      expect(
        container.read(authSessionStatusProvider),
        AuthSessionStatus.authenticated,
      );
    });

    test('Recuperação de senha tem prioridade', () async {
      await repository.signIn(
        email: 'teste@example.com',
        password: 'Senha@123',
      );

      await initializeSession();

      container.read(passwordRecoveryModeProvider.notifier).activate();

      expect(
        container.read(authSessionStatusProvider),
        AuthSessionStatus.passwordRecovery,
      );
    });

    test('Desativa modo de recuperação', () async {
      await repository.signIn(
        email: 'teste@example.com',
        password: 'Senha@123',
      );

      await initializeSession();

      final recovery = container.read(passwordRecoveryModeProvider.notifier);

      recovery.activate();
      recovery.deactivate();

      expect(
        container.read(authSessionStatusProvider),
        AuthSessionStatus.authenticated,
      );
    });

    test('Recuperação não substitui uma sessão válida', () async {
      await initializeSession();

      container.read(passwordRecoveryModeProvider.notifier).activate();

      expect(
        container.read(authSessionStatusProvider),
        AuthSessionStatus.unauthenticated,
      );
    });

    test('Modo de recuperação inicia desativado', () {
      expect(container.read(passwordRecoveryModeProvider), isFalse);
    });

    test('Ativa modo de recuperação', () {
      container.read(passwordRecoveryModeProvider.notifier).activate();

      expect(container.read(passwordRecoveryModeProvider), isTrue);
    });
  });
}
