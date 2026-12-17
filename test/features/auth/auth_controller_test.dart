import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:finantrack/features/auth/presentation/providers/auth_provider.dart';

import 'fakes/fake_auth_repository.dart';

void main() {
  late FakeAuthRepository repository;
  late ProviderContainer container;
  late AuthController controller;

  setUp(() {
    repository = FakeAuthRepository();

    container = ProviderContainer(
      overrides: [authRepositoryProvider.overrideWithValue(repository)],
    );

    controller = container.read(authControllerProvider.notifier);
  });

  tearDown(() async {
    container.dispose();
    await repository.dispose();
  });

  group('AuthController', () {
    test('Inicia sem carregamento e sem erros', () {
      final state = container.read(authControllerProvider);

      expect(state.isLoading, isFalse);
      expect(state.hasError, isFalse);
    });

    test('Realiza login com sucesso', () async {
      final result = await controller.signIn(
        email: 'teste@example.com',
        password: 'Senha@123',
      );

      expect(result, isTrue);
      expect(repository.isAuthenticated, isTrue);
      expect(repository.currentUser, FakeAuthRepository.testUser);
    });

    test('Trata falha durante o login', () async {
      repository.shouldFail = true;

      final result = await controller.signIn(
        email: 'teste@example.com',
        password: 'senha-incorreta',
      );

      final state = container.read(authControllerProvider);

      expect(result, isFalse);
      expect(state.hasError, isTrue);
      expect(repository.isAuthenticated, isFalse);
    });

    test('Apresenta mensagem de erro em português', () async {
      repository.shouldFail = true;

      await controller.signIn(
        email: 'teste@example.com',
        password: 'senha-incorreta',
      );

      final state = container.read(authControllerProvider);

      expect(
        state.error,
        'Não foi possível concluir a operação. '
        'Tente novamente.',
      );
    });

    test('Realiza cadastro com sucesso', () async {
      final result = await controller.signUp(
        fullName: 'Maria Silva',
        email: 'maria@example.com',
        password: 'Senha@123',
      );

      expect(result, isTrue);

      // Cadastro não significa necessariamente
      // que uma sessão foi criada.
      expect(repository.isAuthenticated, isFalse);
    });

    test('Trata falha durante o cadastro', () async {
      repository.shouldFail = true;

      final result = await controller.signUp(
        fullName: 'Maria Silva',
        email: 'maria@example.com',
        password: 'Senha@123',
      );

      expect(result, isFalse);
      expect(container.read(authControllerProvider).hasError, isTrue);
    });

    test('Realiza logout com sucesso', () async {
      await controller.signIn(
        email: 'teste@example.com',
        password: 'Senha@123',
      );

      final result = await controller.signOut();

      expect(result, isTrue);
      expect(repository.isAuthenticated, isFalse);
      expect(repository.currentUser, isNull);
    });

    test('Solicita recuperação de senha', () async {
      final result = await controller.sendPasswordResetEmail(
        email: 'teste@example.com',
      );

      expect(result, isTrue);
      expect(repository.passwordResetRequested, isTrue);
    });

    test('Atualiza a senha', () async {
      final result = await controller.updatePassword(
        newPassword: 'NovaSenha@123',
      );

      expect(result, isTrue);
      expect(repository.passwordUpdated, isTrue);
    });

    test('Reenvia confirmação de e-mail', () async {
      final result = await controller.resendConfirmationEmail(
        email: 'teste@example.com',
      );

      expect(result, isTrue);
      expect(repository.confirmationEmailRequested, isTrue);
    });

    test('Limpa o estado de erro', () async {
      repository.shouldFail = true;

      await controller.signIn(
        email: 'teste@example.com',
        password: 'senha-incorreta',
      );

      expect(container.read(authControllerProvider).hasError, isTrue);

      controller.clearError();

      expect(container.read(authControllerProvider).hasError, isFalse);
    });

    test('Apresenta estado de carregamento', () async {
      repository.operationDelay = const Duration(milliseconds: 50);

      final operation = controller.signIn(
        email: 'teste@example.com',
        password: 'Senha@123',
      );

      expect(container.read(authControllerProvider).isLoading, isTrue);

      await operation;

      expect(container.read(authControllerProvider).isLoading, isFalse);
    });

    test('Impede operações simultâneas', () async {
      repository.operationDelay = const Duration(milliseconds: 50);

      final firstOperation = controller.signIn(
        email: 'teste@example.com',
        password: 'Senha@123',
      );

      final secondResult = await controller.signIn(
        email: 'teste@example.com',
        password: 'Senha@123',
      );

      expect(secondResult, isFalse);
      expect(await firstOperation, isTrue);
    });

    test('Falha no logout preserva a sessão', () async {
      await controller.signIn(
        email: 'teste@example.com',
        password: 'Senha@123',
      );

      repository.shouldFail = true;

      final result = await controller.signOut();

      expect(result, isFalse);
      expect(repository.isAuthenticated, isTrue);
    });
  });
}
