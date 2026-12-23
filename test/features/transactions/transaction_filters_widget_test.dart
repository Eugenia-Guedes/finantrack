import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:finantrack/features/auth/domain/models/auth_user.dart';
import 'package:finantrack/features/auth/presentation/providers/auth_provider.dart';
import 'package:finantrack/features/categories/domain/models/financial_category.dart';
import 'package:finantrack/features/categories/presentation/providers/category_provider.dart';
import 'package:finantrack/features/transactions/domain/models/transaction_filter.dart';
import 'package:finantrack/features/transactions/domain/models/transaction_period.dart';
import 'package:finantrack/features/transactions/domain/models/transaction_sort_order.dart';
import 'package:finantrack/features/transactions/domain/models/transaction_type.dart';
import 'package:finantrack/features/transactions/presentation/providers/transaction_filter_provider.dart';
import 'package:finantrack/features/transactions/presentation/widgets/transaction_filters.dart';

import '../auth/fakes/fake_auth_repository.dart';

final calendarTestSessionProvider =
    NotifierProvider<CalendarTestSessionNotifier, AuthUser?>(
      CalendarTestSessionNotifier.new,
    );

class CalendarTestSessionNotifier extends Notifier<AuthUser?> {
  @override
  AuthUser? build() => null;

  void setUser(AuthUser? user) {
    state = user;
  }
}

void main() {
  late ProviderContainer container;
  late FakeAuthRepository authRepository;

  const categories = [
    FinancialCategory(
      id: 'food',
      userId: 'test-user-001',
      name: 'Alimentação',
      type: TransactionType.expense,
      icon: 'restaurant',
      color: '#3B82F6',
    ),
    FinancialCategory(
      id: 'salary',
      userId: 'test-user-001',
      name: 'Salário',
      type: TransactionType.income,
      icon: 'wallet',
      color: '#10B981',
    ),
    FinancialCategory(
      id: 'fitness',
      userId: 'test-user-001',
      name: 'Academia',
      type: TransactionType.expense,
      icon: 'fitness_center',
      color: '#8B5CF6',
    ),
  ];

  TransactionFilter readFilter() {
    return container.read(transactionFilterProvider);
  }

  Future<void> loadFilters(
    WidgetTester tester, {
    bool darkMode = false,
    Size size = const Size(800, 1200),
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;

    authRepository = FakeAuthRepository();

    await authRepository.signIn(
      email: 'teste@example.com',
      password: 'Password123!',
    );

    container = ProviderContainer(
      overrides: [
        authRepositoryProvider.overrideWithValue(authRepository),
        categoriesProvider.overrideWith((ref) async => categories),
        transactionFilterReferenceDateProvider.overrideWithValue(
          DateTime(2026, 12, 23),
        ),
      ],
    );

    addTearDown(() async {
      await tester.pumpWidget(const SizedBox.shrink());

      container.dispose();

      await authRepository.dispose();

      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          theme: darkMode
              ? ThemeData.dark(useMaterial3: true)
              : ThemeData.light(useMaterial3: true),
          home: const Scaffold(
            body: SingleChildScrollView(
              padding: EdgeInsets.all(16),
              child: TransactionFilters(),
            ),
          ),
        ),
      ),
    );

    await tester.pumpAndSettle();
  }

  Future<void> tapVisible(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Future<void> expandAdvanced(WidgetTester tester) async {
    await tapVisible(
      tester,
      find.byKey(const ValueKey('advanced-transaction-filters')),
    );
  }

  Future<void> selectPeriod(WidgetTester tester, String label) async {
    final dropdown = find.byType(DropdownButtonFormField<TransactionPeriod>);

    await tapVisible(tester, dropdown);

    await tester.tap(find.text(label).last);

    await tester.pumpAndSettle();
  }

  Future<void> selectSort(WidgetTester tester, String label) async {
    final dropdown = find.byType(DropdownButtonFormField<TransactionSortOrder>);

    await tapVisible(tester, dropdown);

    await tester.tap(find.text(label).last);

    await tester.pumpAndSettle();
  }

  Future<void> enterAmount(
    WidgetTester tester,
    String key,
    String value,
  ) async {
    final finder = find.byKey(ValueKey(key));

    await tester.ensureVisible(finder);

    await tester.enterText(finder, value);

    await tester.pumpAndSettle();
  }

  Future<void> applyAmounts(WidgetTester tester) async {
    await tapVisible(tester, find.byKey(const ValueKey('apply-amount-filter')));
  }

  group('TransactionFilters - Interface básica', () {
    testWidgets('Exibe os componentes iniciais', (tester) async {
      await loadFilters(tester);

      expect(find.text('Filtros de transações'), findsOneWidget);
      expect(find.text('Pesquisar transações...'), findsOneWidget);
      expect(find.text('Todas'), findsOneWidget);
      expect(find.text('Receitas'), findsOneWidget);
      expect(find.text('Despesas'), findsOneWidget);
      expect(find.text('Categoria'), findsOneWidget);
      expect(find.text('Período'), findsOneWidget);
      expect(find.text('Filtros avançados'), findsOneWidget);
      expect(readFilter(), const TransactionFilter());
    });

    testWidgets('Atualiza pesquisa ao digitar', (tester) async {
      await loadFilters(tester);

      await tester.enterText(find.byType(TextField).first, 'Academia');

      await tester.pumpAndSettle();

      expect(readFilter().search, 'Academia');
      expect(readFilter().activeFilterCount, 1);
      expect(find.text('1 ativos'), findsOneWidget);
    });

    testWidgets('Limpa pesquisa pelo botão', (tester) async {
      await loadFilters(tester);

      await tester.enterText(find.byType(TextField).first, 'Mercado');

      await tester.pumpAndSettle();

      await tapVisible(tester, find.byTooltip('Limpar pesquisa'));

      expect(readFilter().search, isEmpty);
      expect(readFilter().hasActiveFilters, isFalse);
    });

    testWidgets('Seleciona receitas', (tester) async {
      await loadFilters(tester);

      await tapVisible(tester, find.widgetWithText(ChoiceChip, 'Receitas'));

      expect(readFilter().type, TransactionType.income);
    });

    testWidgets('Seleciona despesas', (tester) async {
      await loadFilters(tester);

      await tapVisible(tester, find.widgetWithText(ChoiceChip, 'Despesas'));

      expect(readFilter().type, TransactionType.expense);
    });

    testWidgets('Seleciona categoria e limpa ao trocar tipo', (tester) async {
      await loadFilters(tester);

      await tapVisible(tester, find.byType(DropdownButtonFormField<String>));

      await tester.tap(find.text('Academia').last);

      await tester.pumpAndSettle();

      expect(readFilter().categoryId, 'fitness');

      await tapVisible(tester, find.widgetWithText(ChoiceChip, 'Receitas'));

      expect(readFilter().categoryId, isNull);
      expect(readFilter().type, TransactionType.income);
    });
  });

  group('TransactionFilters - Períodos', () {
    testWidgets('Seleciona período de hoje', (tester) async {
      await loadFilters(tester);

      await selectPeriod(tester, 'Hoje');

      expect(readFilter().period, TransactionPeriod.today);
      expect(readFilter().startDate, DateTime(2026, 12, 23));
      expect(readFilter().endDate, DateTime(2026, 12, 23));
    });

    testWidgets('Seleciona últimos sete dias', (tester) async {
      await loadFilters(tester);

      await selectPeriod(tester, 'Últimos 7 dias');

      expect(readFilter().period, TransactionPeriod.last7Days);
      expect(readFilter().startDate, DateTime(2026, 12, 17));
      expect(readFilter().endDate, DateTime(2026, 12, 23));
    });

    testWidgets('Seleciona mês atual', (tester) async {
      await loadFilters(tester);

      await selectPeriod(tester, 'Mês atual');

      expect(readFilter().period, TransactionPeriod.currentMonth);
      expect(readFilter().startDate, DateTime(2026, 12, 1));
      expect(readFilter().endDate, DateTime(2026, 12, 31));
    });

    testWidgets('Limpa período selecionado', (tester) async {
      await loadFilters(tester);

      await selectPeriod(tester, 'Mês atual');

      await tapVisible(tester, find.byTooltip('Limpar período'));

      expect(readFilter().period, TransactionPeriod.all);
      expect(readFilter().hasDateFilter, isFalse);
    });
  });

  group('TransactionFilters - Valores monetários', () {
    testWidgets('Expande e recolhe filtros avançados', (tester) async {
      await loadFilters(tester);

      final minimum = find.byKey(const ValueKey('transaction-min-amount'));

      expect(minimum, findsNothing);

      await expandAdvanced(tester);

      expect(minimum, findsOneWidget);
      expect(find.text('Ocultar filtros avançados'), findsOneWidget);

      await expandAdvanced(tester);

      expect(minimum, findsNothing);
    });

    testWidgets('Aplica intervalo monetário válido', (tester) async {
      await loadFilters(tester);

      await expandAdvanced(tester);

      await enterAmount(tester, 'transaction-min-amount', '100,00');

      await enterAmount(tester, 'transaction-max-amount', '500,00');

      await applyAmounts(tester);

      expect(readFilter().minAmountInCents, 10000);
      expect(readFilter().maxAmountInCents, 50000);
      expect(readFilter().activeFilterCount, 1);
    });

    testWidgets('Aceita somente valor mínimo', (tester) async {
      await loadFilters(tester);

      await expandAdvanced(tester);

      await enterAmount(tester, 'transaction-min-amount', '150,50');

      await applyAmounts(tester);

      expect(readFilter().minAmountInCents, 15050);
      expect(readFilter().maxAmountInCents, isNull);
    });

    testWidgets('Aceita somente valor máximo', (tester) async {
      await loadFilters(tester);

      await expandAdvanced(tester);

      await enterAmount(tester, 'transaction-max-amount', '250,00');

      await applyAmounts(tester);

      expect(readFilter().minAmountInCents, isNull);
      expect(readFilter().maxAmountInCents, 25000);
    });

    testWidgets('Rejeita intervalo monetário invertido', (tester) async {
      await loadFilters(tester);

      await expandAdvanced(tester);

      await enterAmount(tester, 'transaction-min-amount', '500,00');

      await enterAmount(tester, 'transaction-max-amount', '100,00');

      await applyAmounts(tester);

      expect(
        find.text('O valor mínimo não pode ser maior que o máximo.'),
        findsOneWidget,
      );

      expect(readFilter().hasAmountFilter, isFalse);
    });

    testWidgets('Rejeita formato monetário inválido', (tester) async {
      await loadFilters(tester);

      await expandAdvanced(tester);

      await enterAmount(tester, 'transaction-min-amount', 'abc');

      await applyAmounts(tester);

      expect(find.text('Informe um valor monetário válido.'), findsOneWidget);

      expect(readFilter().hasAmountFilter, isFalse);
    });

    testWidgets('Limpa os limites monetários e os campos', (tester) async {
      await loadFilters(tester);

      await expandAdvanced(tester);

      await enterAmount(tester, 'transaction-min-amount', '100,00');

      await applyAmounts(tester);

      expect(readFilter().hasAmountFilter, isTrue);

      await tapVisible(tester, find.text('Limpar valores'));

      expect(readFilter().hasAmountFilter, isFalse);

      final field = tester.widget<TextField>(
        find.byKey(const ValueKey('transaction-min-amount')),
      );

      expect(field.controller!.text, isEmpty);
    });
  });

  group('TransactionFilters - Ordenação e integridade', () {
    testWidgets('Altera ordenação para maior valor', (tester) async {
      await loadFilters(tester);

      await expandAdvanced(tester);

      await selectSort(tester, 'Maior valor');

      expect(readFilter().sortOrder, TransactionSortOrder.highestAmount);

      expect(readFilter().activeFilterCount, 0);
      expect(readFilter().hasCustomConfiguration, isTrue);
    });

    testWidgets('Limpa todos os filtros e restaura ordenação', (tester) async {
      await loadFilters(tester);

      final notifier = container.read(transactionFilterProvider.notifier);

      notifier.setType(TransactionType.expense);
      notifier.setCategory('food');
      notifier.setSearch('Mercado');
      notifier.setPeriod(TransactionPeriod.currentMonth);
      notifier.setAmountRange(10000, 50000);
      notifier.setSortOrder(TransactionSortOrder.highestAmount);

      await tester.pumpAndSettle();

      expect(readFilter().activeFilterCount, 5);
      expect(find.text('5 ativos'), findsOneWidget);

      await tapVisible(tester, find.text('Limpar filtros'));

      expect(readFilter(), const TransactionFilter());

      final searchField = tester.widget<TextField>(
        find.byType(TextField).first,
      );

      expect(searchField.controller!.text, isEmpty);
    });

    testWidgets('Funciona em tela compacta com tema escuro', (tester) async {
      await loadFilters(tester, darkMode: true, size: const Size(320, 568));

      await expandAdvanced(tester);

      expect(
        find.byKey(const ValueKey('transaction-min-amount')),
        findsOneWidget,
      );

      expect(
        find.byKey(const ValueKey('transaction-max-amount')),
        findsOneWidget,
      );

      expect(tester.takeException(), isNull);
    });
  });

  group('TransactionFilters - Calendar session regressions', () {
    const user = AuthUser(
      id: 'test-user-001',
      email: 'teste@example.com',
      fullName: 'Usuario A',
      isEmailVerified: true,
    );

    const otherUser = AuthUser(
      id: 'test-user-002',
      email: 'outro@example.com',
      fullName: 'Usuario B',
      isEmailVerified: true,
    );

    final selectedRange = DateTimeRange(
      start: DateTime(2026, 12, 10),
      end: DateTime(2026, 12, 20),
    );

    Finder calendar() => find.byType(DateRangePickerDialog);

    Future<void> settle(WidgetTester tester) async {
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      await tester.pumpAndSettle();
    }

    Future<void> loadCalendar(WidgetTester tester) async {
      tester.view.physicalSize = const Size(800, 1200);
      tester.view.devicePixelRatio = 1;

      container = ProviderContainer(
        overrides: [
          currentUserProvider.overrideWith(
            (ref) => ref.watch(calendarTestSessionProvider),
          ),
          categoriesProvider.overrideWith((ref) async => categories),
          transactionFilterReferenceDateProvider.overrideWithValue(
            DateTime(2026, 12, 23),
          ),
        ],
      );

      container.read(calendarTestSessionProvider.notifier).setUser(user);

      addTearDown(() async {
        await tester.pumpWidget(const SizedBox.shrink());

        container.dispose();

        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            theme: ThemeData.light(useMaterial3: true),
            home: const Scaffold(
              body: SingleChildScrollView(
                padding: EdgeInsets.all(16),
                child: TransactionFilters(),
              ),
            ),
          ),
        ),
      );

      await settle(tester);
    }

    Future<void> changeSession(WidgetTester tester, AuthUser? newUser) async {
      container.read(calendarTestSessionProvider.notifier).setUser(newUser);

      await settle(tester);

      expect(container.read(currentUserProvider)?.id, newUser?.id);
    }

    TransactionPeriod? displayedPeriod(WidgetTester tester) {
      return tester
          .state<FormFieldState<TransactionPeriod>>(
            find.byType(DropdownButtonFormField<TransactionPeriod>),
          )
          .value;
    }

    Future<void> openCalendar(WidgetTester tester) async {
      await selectPeriod(tester, TransactionPeriod.custom.label);

      expect(calendar(), findsOneWidget);
    }

    Future<void> closeCalendar(
      WidgetTester tester, {
      DateTimeRange? result,
    }) async {
      expect(calendar(), findsOneWidget);

      final dialogContext = tester.element(calendar());

      Navigator.of(dialogContext).pop<DateTimeRange>(result);

      await settle(tester);

      expect(calendar(), findsNothing);
    }

    void expectNoDateFilter(WidgetTester tester) {
      expect(readFilter().period, TransactionPeriod.all);
      expect(readFilter().startDate, isNull);
      expect(readFilter().endDate, isNull);
      expect(readFilter().hasDateFilter, isFalse);

      expect(displayedPeriod(tester), TransactionPeriod.all);

      expect(tester.takeException(), isNull);
    }

    void expectSelectedRange(WidgetTester tester) {
      expect(readFilter().period, TransactionPeriod.custom);

      expect(readFilter().startDate, selectedRange.start);
      expect(readFilter().endDate, selectedRange.end);

      expect(displayedPeriod(tester), TransactionPeriod.custom);

      expect(find.text('10/12/2026 - 20/12/2026'), findsOneWidget);

      expect(tester.takeException(), isNull);
    }

    testWidgets('cancel preserves current month and displayed period', (
      tester,
    ) async {
      await loadCalendar(tester);

      await selectPeriod(tester, 'Mês atual');

      final previous = readFilter();

      await openCalendar(tester);
      await closeCalendar(tester);

      expect(readFilter(), previous);

      expect(displayedPeriod(tester), TransactionPeriod.currentMonth);

      expect(tester.takeException(), isNull);
    });

    testWidgets('cancel preserves all periods', (tester) async {
      await loadCalendar(tester);

      await openCalendar(tester);
      await closeCalendar(tester);

      expectNoDateFilter(tester);
    });

    testWidgets('cancel preserves last seven days', (tester) async {
      await loadCalendar(tester);

      await selectPeriod(tester, 'Últimos 7 dias');

      final previous = readFilter();

      await openCalendar(tester);
      await closeCalendar(tester);

      expect(readFilter(), previous);

      expect(displayedPeriod(tester), TransactionPeriod.last7Days);

      expect(tester.takeException(), isNull);
    });

    testWidgets('confirmed custom range updates filter and dropdown', (
      tester,
    ) async {
      await loadCalendar(tester);

      await openCalendar(tester);

      await closeCalendar(tester, result: selectedRange);

      expectSelectedRange(tester);
    });

    testWidgets('discards calendar result after logout', (tester) async {
      await loadCalendar(tester);

      await openCalendar(tester);

      await changeSession(tester, null);

      await closeCalendar(tester, result: selectedRange);

      expectNoDateFilter(tester);
    });

    testWidgets('discards stale calendar after same account login', (
      tester,
    ) async {
      await loadCalendar(tester);

      await openCalendar(tester);

      await changeSession(tester, null);
      await changeSession(tester, user);

      await closeCalendar(tester, result: selectedRange);

      expectNoDateFilter(tester);
    });

    testWidgets('discards calendar after switching users', (tester) async {
      await loadCalendar(tester);

      await openCalendar(tester);

      await changeSession(tester, otherUser);

      await closeCalendar(tester, result: selectedRange);

      expectNoDateFilter(tester);
    });

    testWidgets('discards stale calendar after switching back', (tester) async {
      await loadCalendar(tester);

      await openCalendar(tester);

      await changeSession(tester, otherUser);
      await changeSession(tester, user);

      await closeCalendar(tester, result: selectedRange);

      expectNoDateFilter(tester);
    });

    testWidgets('allows fresh calendar selection after login', (tester) async {
      await loadCalendar(tester);

      await openCalendar(tester);

      await changeSession(tester, null);
      await changeSession(tester, user);

      await closeCalendar(tester, result: selectedRange);

      expectNoDateFilter(tester);

      await openCalendar(tester);

      await closeCalendar(tester, result: selectedRange);

      expectSelectedRange(tester);
    });

    testWidgets('clears filters and input fields on session change', (
      tester,
    ) async {
      await loadCalendar(tester);

      await tester.enterText(find.byType(TextField).first, 'Mercado privado');

      await settle(tester);

      await selectPeriod(tester, 'Mês atual');

      await expandAdvanced(tester);

      await enterAmount(tester, 'transaction-min-amount', '100,00');

      await enterAmount(tester, 'transaction-max-amount', '500,00');

      await applyAmounts(tester);

      await selectSort(tester, 'Maior valor');

      expect(readFilter().hasCustomConfiguration, isTrue);

      await changeSession(tester, otherUser);

      expect(readFilter(), const TransactionFilter());

      expectNoDateFilter(tester);

      final searchField = tester.widget<TextField>(
        find.byType(TextField).first,
      );

      expect(searchField.controller!.text, isEmpty);

      expect(
        find.byKey(const ValueKey('transaction-min-amount')),
        findsNothing,
      );

      await expandAdvanced(tester);

      final minimum = tester.widget<TextField>(
        find.byKey(const ValueKey('transaction-min-amount')),
      );

      final maximum = tester.widget<TextField>(
        find.byKey(const ValueKey('transaction-max-amount')),
      );

      expect(minimum.controller!.text, isEmpty);
      expect(maximum.controller!.text, isEmpty);

      expect(readFilter().sortOrder, TransactionSortOrder.newest);

      expect(tester.takeException(), isNull);
    });
  });
}
