import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:finantrack/core/theme/app_colors.dart';
import 'package:finantrack/features/auth/domain/models/auth_user.dart';
import 'package:finantrack/features/auth/presentation/providers/auth_provider.dart';
import 'package:finantrack/features/categories/domain/models/financial_category.dart';
import 'package:finantrack/features/categories/presentation/providers/category_provider.dart';
import 'package:finantrack/features/transactions/domain/models/financial_transaction.dart';
import 'package:finantrack/features/transactions/domain/models/transaction_type.dart';
import 'package:finantrack/features/transactions/presentation/providers/transaction_provider.dart';
import 'package:finantrack/features/transactions/presentation/screens/transaction_form_screen.dart';

import 'fakes/fake_transaction_repository.dart';

final formTestSessionProvider =
    NotifierProvider<FormTestSessionNotifier, AuthUser?>(
      FormTestSessionNotifier.new,
    );

class FormTestSessionNotifier extends Notifier<AuthUser?> {
  @override
  AuthUser? build() => null;

  void setUser(AuthUser? user) {
    state = user;
  }
}

void main() {
  late FakeTransactionRepository repository;

  const user = AuthUser(
    id: 'test-user-001',
    email: 'teste@example.com',
    fullName: 'Usuário Teste',
    isEmailVerified: true,
  );

  const otherUser = AuthUser(
    id: 'test-user-002',
    email: 'outro@example.com',
    fullName: 'Outro Usuário',
    isEmailVerified: true,
  );

  const categories = <FinancialCategory>[
    FinancialCategory(
      id: 'salary',
      userId: 'test-user-001',
      name: 'Salário',
      type: TransactionType.income,
      icon: 'wallet',
      color: '#10B981',
    ),
    FinancialCategory(
      id: 'freelance',
      userId: 'test-user-001',
      name: 'Freelance',
      type: TransactionType.income,
      icon: 'work',
      color: '#059669',
    ),
    FinancialCategory(
      id: 'food',
      userId: 'test-user-001',
      name: 'Alimentação',
      type: TransactionType.expense,
      icon: 'restaurant',
      color: '#3B82F6',
    ),
    FinancialCategory(
      id: 'transport',
      userId: 'test-user-001',
      name: 'Transporte',
      type: TransactionType.expense,
      icon: 'directions_car',
      color: '#F59E0B',
    ),
  ];

  setUp(() {
    repository = FakeTransactionRepository();
  });

  Finder getField(String label) {
    return find.byWidgetPredicate(
      (widget) => widget is TextField && widget.decoration?.labelText == label,
    );
  }

  Finder categoryField() {
    return find.byType(DropdownButtonFormField<String>);
  }

  Finder saveButton({bool editing = false}) {
    return find.widgetWithText(
      FilledButton,
      editing ? 'Salvar alterações' : 'Salvar transação',
    );
  }

  FinancialTransaction existingTransaction() {
    final date = DateTime(2026, 12, 17);

    return FinancialTransaction(
      id: 'existing-001',
      userId: user.id,
      categoryId: 'food',
      description: 'Supermercado',
      amountInCents: 15075,
      type: TransactionType.expense,
      transactionDate: date,
      notes: 'Compras da semana',
      createdAt: date.toUtc(),
      updatedAt: date.toUtc(),
    );
  }

  Future<ProviderContainer> openForm(
    WidgetTester tester, {
    FinancialTransaction? transaction,
    List<FinancialCategory> availableCategories = categories,
  }) async {
    await tester.binding.setSurfaceSize(const Size(1280, 1200));

    final container = ProviderContainer(
      overrides: [
        currentUserProvider.overrideWith(
          (ref) => ref.watch(formTestSessionProvider),
        ),
        transactionRepositoryProvider.overrideWithValue(repository),
        visibleCategoriesProvider.overrideWith((ref) {
          final currentUser = ref.watch(currentUserProvider);

          return AsyncData(
            availableCategories
                .where((category) => category.userId == currentUser?.id)
                .toList(),
          );
        }),
      ],
    );

    container.read(formTestSessionProvider.notifier).setUser(user);

    addTearDown(() async {
      await tester.pumpWidget(const SizedBox.shrink());

      container.dispose();

      await tester.binding.setSurfaceSize(null);
    });

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) {
                return Center(
                  child: FilledButton(
                    onPressed: () {
                      Navigator.of(context).push<bool>(
                        MaterialPageRoute(
                          builder: (context) =>
                              TransactionFormScreen(transaction: transaction),
                        ),
                      );
                    },
                    child: const Text('Abrir formulário'),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );

    await tester.pumpAndSettle();

    await tester.tap(find.text('Abrir formulário'));

    await tester.pumpAndSettle();

    return container;
  }

  Future<void> changeSession(
    WidgetTester tester,
    ProviderContainer container,
    AuthUser? newUser,
  ) async {
    container.read(formTestSessionProvider.notifier).setUser(newUser);

    await tester.pump();
    await tester.pumpAndSettle();
  }

  void expectBlockedForm() {
    expect(find.text('Sessão alterada'), findsOneWidget);

    expect(find.text('Sua sessão foi alterada'), findsOneWidget);

    expect(find.byIcon(Icons.lock_outline), findsOneWidget);

    expect(getField('Valor'), findsNothing);
    expect(getField('Descrição'), findsNothing);
    expect(getField('Observações (opcional)'), findsNothing);
    expect(categoryField(), findsNothing);
    expect(saveButton(), findsNothing);
    expect(saveButton(editing: true), findsNothing);

    expect(find.text('Voltar'), findsOneWidget);
  }

  Future<void> tapText(WidgetTester tester, String text) async {
    final finder = find.text(text).last;

    await tester.ensureVisible(finder);
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Future<void> selectCategory(WidgetTester tester, String categoryName) async {
    await tester.ensureVisible(categoryField());

    await tester.tap(categoryField());

    await tester.pumpAndSettle();

    await tester.tap(find.text(categoryName).last);

    await tester.pumpAndSettle();
  }

  Future<void> fillForm(
    WidgetTester tester, {
    String amount = '150,75',
    String description = 'Supermercado',
    String? category = 'Alimentação',
    String notes = 'Compras da semana',
  }) async {
    await tester.enterText(getField('Valor'), amount);

    await tester.enterText(getField('Descrição'), description);

    if (category != null) {
      await selectCategory(tester, category);
    }

    await tester.enterText(getField('Observações (opcional)'), notes);

    await tester.pumpAndSettle();
  }

  Future<void> submit(WidgetTester tester, {bool editing = false}) async {
    final finder = saveButton(editing: editing);

    await tester.ensureVisible(finder);
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  List<String?> categoryIds(WidgetTester tester) {
    final dropdown = tester.widget<DropdownButton<String>>(
      find.descendant(
        of: categoryField(),
        matching: find.byType(DropdownButton<String>),
      ),
    );

    return dropdown.items!.map((item) => item.value).toList();
  }

  group('TransactionFormScreen - Interface', () {
    testWidgets('Exibe formulário de nova transação', (tester) async {
      await openForm(tester);

      expect(find.text('Nova transação'), findsOneWidget);
      expect(find.text('Tipo de transação'), findsOneWidget);
      expect(getField('Valor'), findsOneWidget);
      expect(getField('Descrição'), findsOneWidget);
      expect(categoryField(), findsOneWidget);

      expect(getField('Observações (opcional)'), findsOneWidget);

      expect(saveButton(), findsOneWidget);
      expect(find.text('Cancelar'), findsOneWidget);
    });

    testWidgets('Seleciona despesa por padrão', (tester) async {
      await openForm(tester);

      final amountField = tester.widget<TextField>(getField('Valor'));

      expect(amountField.style?.color, AppColors.expense);
    });

    testWidgets('Permite selecionar receita', (tester) async {
      await openForm(tester);

      await tapText(tester, 'Receita');

      final amountField = tester.widget<TextField>(getField('Valor'));

      expect(amountField.style?.color, AppColors.income);
    });

    testWidgets('Exibe somente categorias de despesas', (tester) async {
      await openForm(tester);

      expect(categoryIds(tester), unorderedEquals(['food', 'transport']));
    });

    testWidgets('Exibe somente categorias de receitas', (tester) async {
      await openForm(tester);

      await tapText(tester, 'Receita');

      expect(categoryIds(tester), unorderedEquals(['salary', 'freelance']));
    });

    testWidgets('Limpa categoria ao alterar tipo', (tester) async {
      await openForm(tester);

      await selectCategory(tester, 'Alimentação');

      final selectedBefore = tester.state<FormFieldState<String>>(
        categoryField(),
      );

      expect(selectedBefore.value, 'food');

      await tapText(tester, 'Receita');

      final selectedAfter = tester.state<FormFieldState<String>>(
        categoryField(),
      );

      expect(selectedAfter.value, isNull);
    });
  });

  group('TransactionFormScreen - Validação', () {
    testWidgets('Valida descrição obrigatória', (tester) async {
      await openForm(tester);

      await fillForm(tester, description: '');

      await submit(tester);

      expect(find.text('Informe a descrição.'), findsOneWidget);

      expect(repository.createCalls, 0);
    });

    testWidgets('Valida valor obrigatório', (tester) async {
      await openForm(tester);

      await fillForm(tester, amount: '');

      await submit(tester);

      expect(find.text('Informe o valor.'), findsOneWidget);

      expect(repository.createCalls, 0);
    });

    testWidgets('Rejeita valor igual a zero', (tester) async {
      await openForm(tester);

      await fillForm(tester, amount: '0,00');

      await submit(tester);

      expect(find.text('O valor deve ser maior que zero.'), findsOneWidget);

      expect(repository.createCalls, 0);
    });

    testWidgets('Rejeita valor monetário inválido', (tester) async {
      await openForm(tester);

      await fillForm(tester, amount: '12,345');

      await submit(tester);

      expect(find.text('Informe um valor monetário válido.'), findsOneWidget);

      expect(repository.createCalls, 0);
    });

    testWidgets('Valida categoria obrigatória', (tester) async {
      await openForm(tester);

      await fillForm(tester, category: null);

      await submit(tester);

      expect(find.text('Selecione uma categoria.'), findsOneWidget);

      expect(repository.createCalls, 0);
    });
  });

  group('TransactionFormScreen - Cadastro', () {
    testWidgets('Cadastra despesa corretamente', (tester) async {
      await openForm(tester);

      await fillForm(tester);

      await submit(tester);

      expect(repository.createCalls, 1);
      expect(repository.transactions.length, 1);

      final transaction = repository.transactions.single;

      expect(transaction.description, 'Supermercado');
      expect(transaction.amountInCents, 15075);
      expect(transaction.categoryId, 'food');
      expect(transaction.type, TransactionType.expense);
      expect(transaction.notes, 'Compras da semana');
      expect(transaction.userId, user.id);

      expect(find.text('Abrir formulário'), findsOneWidget);
    });

    testWidgets('Cadastra receita corretamente', (tester) async {
      await openForm(tester);

      await tapText(tester, 'Receita');

      await fillForm(
        tester,
        amount: '7.500,00',
        description: 'Salário mensal',
        category: 'Salário',
        notes: '',
      );

      await submit(tester);

      expect(repository.createCalls, 1);

      final transaction = repository.transactions.single;

      expect(transaction.description, 'Salário mensal');
      expect(transaction.amountInCents, 750000);
      expect(transaction.categoryId, 'salary');
      expect(transaction.type, TransactionType.income);
      expect(transaction.notes, isNull);
    });

    testWidgets('Preserva precisão dos centavos', (tester) async {
      await openForm(tester);

      await fillForm(tester, amount: '0,01', description: 'Teste de precisão');

      await submit(tester);

      expect(repository.createCalls, 1);

      expect(repository.transactions.single.amountInCents, 1);
    });
  });

  group('TransactionFormScreen - Edição', () {
    testWidgets('Preenche campos durante edição', (tester) async {
      final transaction = existingTransaction();

      repository.seed([transaction]);

      await openForm(tester, transaction: transaction);

      expect(find.text('Editar transação'), findsOneWidget);

      expect(
        tester.widget<TextField>(getField('Valor')).controller?.text,
        '150,75',
      );

      expect(
        tester.widget<TextField>(getField('Descrição')).controller?.text,
        'Supermercado',
      );

      expect(
        tester
            .widget<TextField>(getField('Observações (opcional)'))
            .controller
            ?.text,
        'Compras da semana',
      );

      expect(
        tester.state<FormFieldState<String>>(categoryField()).value,
        'food',
      );

      expect(find.text('Data: 17/12/2026'), findsOneWidget);

      expect(saveButton(editing: true), findsOneWidget);
    });

    testWidgets('Salva alterações de transação existente', (tester) async {
      final transaction = existingTransaction();

      repository.seed([transaction]);

      await openForm(tester, transaction: transaction);

      await fillForm(
        tester,
        amount: '200,50',
        description: 'Mercado atualizado',
        notes: 'Valor corrigido',
      );

      await submit(tester, editing: true);

      expect(repository.updateCalls, 1);
      expect(repository.createCalls, 0);
      expect(repository.transactions.length, 1);

      final updated = repository.transactions.single;

      expect(updated.id, transaction.id);
      expect(updated.description, 'Mercado atualizado');
      expect(updated.amountInCents, 20050);
      expect(updated.notes, 'Valor corrigido');
      expect(updated.createdAt, transaction.createdAt);

      expect(find.text('Abrir formulário'), findsOneWidget);
    });
  });

  group('TransactionFormScreen - Estados e segurança', () {
    testWidgets('Exibe mensagem de erro ao salvar', (tester) async {
      repository.shouldFail = true;

      await openForm(tester);

      await fillForm(tester);

      await submit(tester);

      expect(
        find.text('Ocorreu um erro inesperado. Tente novamente.'),
        findsOneWidget,
      );

      expect(repository.createCalls, 1);
      expect(repository.transactions, isEmpty);

      expect(find.text('Nova transação'), findsOneWidget);
    });

    testWidgets('Bloqueia novos salvamentos durante operação', (tester) async {
      repository.operationDelay = const Duration(seconds: 2);

      await openForm(tester);

      await fillForm(tester);

      final button = saveButton();

      await tester.ensureVisible(button);

      await tester.tap(button);

      await tester.pump();

      expect(find.text('Salvando...'), findsOneWidget);

      final loadingButton = find.widgetWithText(FilledButton, 'Salvando...');

      expect(tester.widget<FilledButton>(loadingButton).onPressed, isNull);

      final cancelButton = find.widgetWithText(OutlinedButton, 'Cancelar');

      expect(tester.widget<OutlinedButton>(cancelButton).onPressed, isNull);

      expect(tester.widget<TextField>(getField('Valor')).enabled, isFalse);

      expect(repository.createCalls, 1);

      await tester.pump(const Duration(seconds: 3));

      await tester.pumpAndSettle();

      expect(repository.createCalls, 1);
      expect(repository.transactions.length, 1);

      expect(find.text('Abrir formulário'), findsOneWidget);
    });

    testWidgets('Permite cancelar sem salvar', (tester) async {
      await openForm(tester);

      await fillForm(tester);

      await tapText(tester, 'Cancelar');

      expect(find.text('Abrir formulário'), findsOneWidget);

      expect(repository.createCalls, 0);
      expect(repository.updateCalls, 0);
      expect(repository.transactions, isEmpty);
    });

    testWidgets('Desabilita salvamento sem categorias', (tester) async {
      await openForm(tester, availableCategories: []);

      final button = tester.widget<FilledButton>(saveButton());

      expect(button.onPressed, isNull);
      expect(repository.createCalls, 0);
    });
  });

  group('TransactionFormScreen - Proteção de sessão', () {
    testWidgets('Permite salvar enquanto a sessão permanece válida', (
      tester,
    ) async {
      final container = await openForm(tester);

      expect(container.read(currentUserProvider)?.id, user.id);

      expect(find.text('Nova transação'), findsOneWidget);

      expect(find.text('Sessão alterada'), findsNothing);

      await fillForm(tester);

      await submit(tester);

      expect(repository.createCalls, 1);
      expect(repository.transactions.length, 1);

      expect(repository.transactions.single.userId, user.id);

      expect(find.text('Abrir formulário'), findsOneWidget);
    });

    testWidgets('Bloqueia formulário após logout', (tester) async {
      final container = await openForm(tester);

      await fillForm(
        tester,
        description: 'Despesa privada do usuário A',
        notes: 'Informação financeira confidencial',
      );

      await changeSession(tester, container, null);

      expect(container.read(currentUserProvider), isNull);

      expectBlockedForm();

      expect(find.text('Despesa privada do usuário A'), findsNothing);

      expect(find.text('Informação financeira confidencial'), findsNothing);

      expect(repository.createCalls, 0);
      expect(repository.updateCalls, 0);
      expect(repository.transactions, isEmpty);

      await tapText(tester, 'Voltar');

      expect(find.text('Abrir formulário'), findsOneWidget);
    });

    testWidgets('Oculta dados anteriores ao trocar de usuário', (tester) async {
      final container = await openForm(tester);

      await fillForm(
        tester,
        amount: '999,99',
        description: 'Transação exclusiva do usuário A',
        notes: 'Observação privada A',
      );

      await changeSession(tester, container, otherUser);

      expect(container.read(currentUserProvider)?.id, otherUser.id);

      expectBlockedForm();

      expect(find.text('Transação exclusiva do usuário A'), findsNothing);

      expect(find.text('Observação privada A'), findsNothing);

      expect(find.text('999,99'), findsNothing);

      expect(repository.createCalls, 0);
      expect(repository.updateCalls, 0);
      expect(repository.transactions, isEmpty);
    });

    testWidgets('Formulário antigo permanece bloqueado ao retornar à conta', (
      tester,
    ) async {
      final container = await openForm(tester);

      await fillForm(tester, description: 'Formulário da sessão anterior');

      await changeSession(tester, container, otherUser);

      expectBlockedForm();

      await changeSession(tester, container, user);

      expect(container.read(currentUserProvider)?.id, user.id);

      // O formulário antigo não pode ser reativado.
      expectBlockedForm();

      expect(repository.createCalls, 0);

      // Fecha o formulário invalidado.
      await tapText(tester, 'Voltar');

      // Abre uma nova instância do formulário.
      await tapText(tester, 'Abrir formulário');

      expect(find.text('Nova transação'), findsOneWidget);

      expect(find.text('Sessão alterada'), findsNothing);

      final descriptionField = tester.widget<TextField>(getField('Descrição'));

      expect(descriptionField.controller?.text, isEmpty);

      // O novo formulário deve funcionar normalmente.
      await fillForm(tester, description: 'Transação da nova sessão');

      await submit(tester);

      expect(repository.createCalls, 1);

      expect(
        repository.transactions.single.description,
        'Transação da nova sessão',
      );
    });

    testWidgets('Bloqueia edição de transação pertencente a outro usuário', (
      tester,
    ) async {
      final date = DateTime(2026, 12, 17);

      final foreignTransaction = FinancialTransaction(
        id: 'foreign-transaction-001',
        userId: otherUser.id,
        categoryId: 'foreign-category',
        description: 'Transação privada do usuário B',
        amountInCents: 50000,
        type: TransactionType.expense,
        transactionDate: date,
        notes: 'Observação privada do usuário B',
        createdAt: date.toUtc(),
        updatedAt: date.toUtc(),
      );

      repository.seed([foreignTransaction]);

      await openForm(tester, transaction: foreignTransaction);

      expectBlockedForm();

      expect(find.text('Editar transação'), findsNothing);

      expect(find.text('Transação privada do usuário B'), findsNothing);

      expect(find.text('Observação privada do usuário B'), findsNothing);

      expect(repository.updateCalls, 0);
      expect(repository.createCalls, 0);
    });

    testWidgets(
      'Troca de sessão durante salvamento mantém formulário bloqueado',
      (tester) async {
        repository.operationDelay = const Duration(seconds: 5);

        final container = await openForm(tester);

        await fillForm(tester, description: 'Operação iniciada pelo usuário A');

        final button = saveButton();

        await tester.ensureVisible(button);
        await tester.tap(button);
        await tester.pump();

        expect(find.text('Salvando...'), findsOneWidget);

        expect(repository.createCalls, 1);

        // Altera a sessão antes da conclusão do salvamento.
        container.read(formTestSessionProvider.notifier).setUser(otherUser);

        await tester.pump();
        await tester.pumpAndSettle();

        expectBlockedForm();

        // Permite que a operação antiga termine.
        await tester.pump(const Duration(seconds: 6));

        await tester.pumpAndSettle();

        expect(container.read(currentUserProvider)?.id, otherUser.id);

        // O resultado antigo não pode fechar ou reativar
        // o formulário invalidado.
        expectBlockedForm();

        expect(find.text('Abrir formulário'), findsNothing);

        final operation = container.read(transactionControllerProvider);

        expect(operation.isLoading, isFalse);
        expect(operation.hasError, isFalse);

        expect(repository.createCalls, 1);

        expect(
          repository.transactions.every(
            (transaction) => transaction.userId == user.id,
          ),
          isTrue,
        );

        expect(tester.takeException(), isNull);

        await tapText(tester, 'Voltar');

        expect(find.text('Abrir formulário'), findsOneWidget);
      },
    );
  });
}
