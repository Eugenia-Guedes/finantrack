import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:finantrack/features/auth/domain/models/auth_user.dart';
import 'package:finantrack/features/auth/presentation/providers/auth_provider.dart';
import 'package:finantrack/features/transactions/domain/models/transaction_input.dart';
import 'package:finantrack/features/transactions/domain/models/transaction_type.dart';
import 'package:finantrack/features/transactions/presentation/providers/transaction_provider.dart';

import 'fakes/fake_transaction_repository.dart';

void main() {
  late FakeTransactionRepository repository;
  late ProviderContainer container;
  late TransactionController controller;

  const user = AuthUser(
    id: 'test-user-001',
    email: 'teste@example.com',
    fullName: 'Usuário Teste',
    isEmailVerified: true,
  );

  TransactionInput createInput({
    String description = 'Supermercado',
    int amountInCents = 15075,
  }) {
    return TransactionInput(
      categoryId: 'category-001',
      description: description,
      amountInCents: amountInCents,
      type: TransactionType.expense,
      transactionDate: DateTime(2026, 12, 17),
    );
  }

  setUp(() {
    repository = FakeTransactionRepository();

    container = ProviderContainer(
      overrides: [
        currentUserProvider.overrideWith((ref) => user),
        transactionRepositoryProvider.overrideWithValue(repository),
      ],
    );

    controller = container.read(transactionControllerProvider.notifier);
  });

  tearDown(() {
    container.dispose();
  });

  group('TransactionController', () {
    test('Inicia sem carregamento ou erro', () {
      final state = container.read(transactionControllerProvider);

      expect(state.isLoading, isFalse);
      expect(state.hasError, isFalse);
    });

    test('Cadastra transação válida', () async {
      final result = await controller.createTransaction(createInput());

      expect(result, isTrue);
      expect(repository.transactions.length, 1);
      expect(repository.createCalls, 1);
    });

    test('Preserva valor em centavos no cadastro', () async {
      await controller.createTransaction(createInput(amountInCents: 15075));

      expect(repository.transactions.first.amountInCents, 15075);
    });

    test('Rejeita descrição vazia', () async {
      final result = await controller.createTransaction(
        createInput(description: ''),
      );

      expect(result, isFalse);
      expect(repository.createCalls, 0);

      expect(container.read(transactionControllerProvider).hasError, isTrue);
    });

    test('Rejeita valor zero', () async {
      final result = await controller.createTransaction(
        createInput(amountInCents: 0),
      );

      expect(result, isFalse);
      expect(repository.createCalls, 0);
    });

    test('Rejeita valor negativo', () async {
      final result = await controller.createTransaction(
        createInput(amountInCents: -100),
      );

      expect(result, isFalse);
      expect(repository.createCalls, 0);
    });

    test('Edita transação existente', () async {
      final transaction = await repository.createTransaction(createInput());

      final result = await controller.updateTransaction(
        transaction.id,
        createInput(description: 'Mercado atualizado', amountInCents: 20000),
      );

      expect(result, isTrue);
      expect(repository.updateCalls, 1);

      expect(repository.transactions.first.description, 'Mercado atualizado');

      expect(repository.transactions.first.amountInCents, 20000);
    });

    test('Rejeita edição com dados inválidos', () async {
      final transaction = await repository.createTransaction(createInput());

      final result = await controller.updateTransaction(
        transaction.id,
        createInput(amountInCents: 0),
      );

      expect(result, isFalse);
      expect(repository.updateCalls, 0);
    });

    test('Trata edição de transação inexistente', () async {
      final result = await controller.updateTransaction(
        'invalid-id',
        createInput(),
      );

      expect(result, isFalse);

      expect(
        container.read(transactionControllerProvider).error,
        'A transação não foi encontrada.',
      );
    });

    test('Exclui transação existente', () async {
      final transaction = await repository.createTransaction(createInput());

      final result = await controller.deleteTransaction(transaction.id);

      expect(result, isTrue);
      expect(repository.transactions, isEmpty);
      expect(repository.deleteCalls, 1);
    });

    test('Trata exclusão de transação inexistente', () async {
      final result = await controller.deleteTransaction('invalid-id');

      expect(result, isFalse);

      expect(container.read(transactionControllerProvider).hasError, isTrue);
    });

    test('Trata falha do repositório', () async {
      repository.shouldFail = true;

      final result = await controller.createTransaction(createInput());

      expect(result, isFalse);
      expect(repository.transactions, isEmpty);

      expect(
        container.read(transactionControllerProvider).error,
        'Ocorreu um erro inesperado. Tente novamente.',
      );
    });

    test('Limpa mensagens de erro', () async {
      await controller.createTransaction(createInput(description: ''));

      controller.clearError();

      expect(container.read(transactionControllerProvider).hasError, isFalse);
    });

    test('Controla estado de carregamento', () async {
      repository.operationDelay = const Duration(milliseconds: 50);

      final operation = controller.createTransaction(createInput());

      expect(container.read(transactionControllerProvider).isLoading, isTrue);

      await operation;

      expect(container.read(transactionControllerProvider).isLoading, isFalse);
    });

    test('Impede operações simultâneas', () async {
      repository.operationDelay = const Duration(milliseconds: 50);

      final first = controller.createTransaction(createInput());

      final second = await controller.createTransaction(createInput());

      expect(second, isFalse);
      expect(await first, isTrue);
      expect(repository.createCalls, 1);
    });

    test('Impede cadastro sem autenticação', () async {
      final anonymousContainer = ProviderContainer(
        overrides: [
          currentUserProvider.overrideWith((ref) => null),
          transactionRepositoryProvider.overrideWithValue(repository),
        ],
      );

      addTearDown(anonymousContainer.dispose);

      final anonymousController = anonymousContainer.read(
        transactionControllerProvider.notifier,
      );

      final result = await anonymousController.createTransaction(createInput());

      expect(result, isFalse);
      expect(repository.createCalls, 0);
    });
  });
}
