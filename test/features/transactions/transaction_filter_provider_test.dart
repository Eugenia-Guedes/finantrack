import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:finantrack/features/auth/presentation/providers/auth_provider.dart';
import 'package:finantrack/features/transactions/domain/models/transaction_filter.dart';
import 'package:finantrack/features/transactions/domain/models/transaction_period.dart';
import 'package:finantrack/features/transactions/domain/models/transaction_sort_order.dart';
import 'package:finantrack/features/transactions/domain/models/transaction_type.dart';
import 'package:finantrack/features/transactions/domain/utils/transaction_validators.dart';
import 'package:finantrack/features/transactions/presentation/providers/transaction_filter_provider.dart';

import '../auth/fakes/fake_auth_repository.dart';

void main() {
  late ProviderContainer container;
  late FakeAuthRepository authRepository;
  late TransactionFilterNotifier notifier;

  final referenceDate = DateTime(2026, 12, 23, 15, 30);

  TransactionFilter readFilter() {
    return container.read(transactionFilterProvider);
  }

  setUp(() async {
    authRepository = FakeAuthRepository();

    await authRepository.signIn(
      email: 'teste@example.com',
      password: 'Password123!',
    );

    container = ProviderContainer(
      overrides: [
        authRepositoryProvider.overrideWithValue(authRepository),
        transactionFilterReferenceDateProvider.overrideWithValue(referenceDate),
      ],
    );

    container.listen(authStateProvider, (_, _) {}, fireImmediately: true);

    await container.read(authStateProvider.future);

    container.listen(
      transactionFilterProvider,
      (_, _) {},
      fireImmediately: true,
    );

    await container.pump();

    notifier = container.read(transactionFilterProvider.notifier);
  });

  tearDown(() async {
    container.dispose();
    await authRepository.dispose();
  });

  group('TransactionFilterNotifier - Estado', () {
    test('Inicia com configuração padrão', () {
      expect(readFilter(), const TransactionFilter());
    });

    test('Atualiza tipo da transação', () {
      notifier.setType(TransactionType.expense);

      expect(readFilter().type, TransactionType.expense);
    });

    test('Limpa categoria ao alterar tipo', () {
      notifier.setCategory('food');

      notifier.setType(TransactionType.income);

      expect(readFilter().categoryId, isNull);
      expect(readFilter().type, TransactionType.income);
    });

    test('Seleciona e remove categoria', () {
      notifier.setCategory('food');

      expect(readFilter().categoryId, 'food');

      notifier.setCategory(null);

      expect(readFilter().categoryId, isNull);
    });

    test('Atualiza pesquisa', () {
      notifier.setSearch('Supermercado');

      expect(readFilter().search, 'Supermercado');
      expect(readFilter().activeFilterCount, 1);
    });
  });

  group('TransactionFilterNotifier - Períodos', () {
    test('Seleciona período de hoje', () {
      notifier.setPeriod(TransactionPeriod.today);

      final filter = readFilter();

      expect(filter.startDate, DateTime(2026, 12, 23));
      expect(filter.endDate, DateTime(2026, 12, 23));
      expect(filter.period, TransactionPeriod.today);
    });

    test('Seleciona últimos sete dias inclusivos', () {
      notifier.setPeriod(TransactionPeriod.last7Days);

      final filter = readFilter();

      expect(filter.startDate, DateTime(2026, 12, 17));
      expect(filter.endDate, DateTime(2026, 12, 23));
      expect(filter.period, TransactionPeriod.last7Days);
    });

    test('Seleciona últimos trinta dias inclusivos', () {
      notifier.setPeriod(TransactionPeriod.last30Days);

      final filter = readFilter();

      expect(filter.startDate, DateTime(2026, 11, 24));
      expect(filter.endDate, DateTime(2026, 12, 23));
      expect(filter.period, TransactionPeriod.last30Days);
    });

    test('Seleciona mês atual completo', () {
      notifier.setPeriod(TransactionPeriod.currentMonth);

      final filter = readFilter();

      expect(filter.startDate, DateTime(2026, 12, 1));
      expect(filter.endDate, DateTime(2026, 12, 31));
      expect(filter.period, TransactionPeriod.currentMonth);
    });

    test('Seleciona mês anterior completo', () {
      notifier.setPeriod(TransactionPeriod.previousMonth);

      final filter = readFilter();

      expect(filter.startDate, DateTime(2026, 11, 1));
      expect(filter.endDate, DateTime(2026, 11, 30));
      expect(filter.period, TransactionPeriod.previousMonth);
    });

    test('Seleciona ano atual completo', () {
      notifier.setPeriod(TransactionPeriod.currentYear);

      final filter = readFilter();

      expect(filter.startDate, DateTime(2026, 1, 1));
      expect(filter.endDate, DateTime(2026, 12, 31));
      expect(filter.period, TransactionPeriod.currentYear);
    });

    test('Seleciona período personalizado normalizando horários', () {
      notifier.setDateRange(
        DateTime(2026, 10, 1, 15, 30),
        DateTime(2026, 10, 31, 23, 59),
      );

      final filter = readFilter();

      expect(filter.startDate, DateTime(2026, 10, 1));
      expect(filter.endDate, DateTime(2026, 10, 31));
      expect(filter.period, TransactionPeriod.custom);
    });

    test('Rejeita período personalizado invertido', () {
      expect(
        () => notifier.setDateRange(
          DateTime(2026, 12, 31),
          DateTime(2026, 12, 1),
        ),
        throwsArgumentError,
      );

      expect(readFilter(), const TransactionFilter());
    });

    test('Remove datas ao selecionar todos os períodos', () {
      notifier.setPeriod(TransactionPeriod.currentMonth);
      notifier.setPeriod(TransactionPeriod.all);

      final filter = readFilter();

      expect(filter.startDate, isNull);
      expect(filter.endDate, isNull);
      expect(filter.period, TransactionPeriod.all);
      expect(filter.hasDateFilter, isFalse);
    });
  });

  group('TransactionFilterNotifier - Valores', () {
    test('Aplica intervalo monetário válido', () {
      notifier.setAmountRange(10000, 50000);

      final filter = readFilter();

      expect(filter.minAmountInCents, 10000);
      expect(filter.maxAmountInCents, 50000);
      expect(filter.hasAmountFilter, isTrue);
    });

    test('Aceita somente valor mínimo', () {
      notifier.setAmountRange(10000, null);

      expect(readFilter().minAmountInCents, 10000);
      expect(readFilter().maxAmountInCents, isNull);
    });

    test('Aceita somente valor máximo', () {
      notifier.setAmountRange(null, 50000);

      expect(readFilter().minAmountInCents, isNull);
      expect(readFilter().maxAmountInCents, 50000);
    });

    test('Aceita zero e limite máximo permitido', () {
      notifier.setAmountRange(0, TransactionValidators.maxAmountInCents);

      expect(readFilter().minAmountInCents, 0);

      expect(
        readFilter().maxAmountInCents,
        TransactionValidators.maxAmountInCents,
      );
    });

    test('Rejeita valor mínimo negativo', () {
      expect(() => notifier.setAmountRange(-100, 50000), throwsArgumentError);
    });

    test('Rejeita valor máximo negativo', () {
      expect(() => notifier.setAmountRange(null, -100), throwsArgumentError);
    });

    test('Rejeita valores acima do limite permitido', () {
      final invalid = TransactionValidators.maxAmountInCents + 1;

      expect(() => notifier.setAmountRange(invalid, null), throwsArgumentError);

      expect(() => notifier.setAmountRange(null, invalid), throwsArgumentError);
    });

    test('Rejeita intervalo invertido preservando estado anterior', () {
      notifier.setAmountRange(10000, 50000);

      final before = readFilter();

      expect(() => notifier.setAmountRange(60000, 20000), throwsArgumentError);

      expect(readFilter(), before);
    });

    test('Limpa intervalo monetário preservando outros filtros', () {
      notifier.setType(TransactionType.expense);
      notifier.setAmountRange(10000, 50000);

      notifier.clearAmountRange();

      expect(readFilter().hasAmountFilter, isFalse);
      expect(readFilter().type, TransactionType.expense);
    });
  });

  group('TransactionFilterNotifier - Ordenação e sessão', () {
    test('Permite todas as opções de ordenação', () {
      for (final order in TransactionSortOrder.values) {
        notifier.setSortOrder(order);

        expect(readFilter().sortOrder, order);
      }

      expect(readFilter().hasActiveFilters, isFalse);
    });

    test('Restaura todas as configurações após limpeza e logout', () async {
      void configureFilters() {
        notifier.setType(TransactionType.expense);
        notifier.setCategory('food');
        notifier.setSearch('Mercado');
        notifier.setPeriod(TransactionPeriod.currentMonth);
        notifier.setAmountRange(10000, 50000);
        notifier.setSortOrder(TransactionSortOrder.highestAmount);
      }

      configureFilters();

      expect(readFilter().activeFilterCount, 5);

      notifier.clearFilters();

      expect(readFilter(), const TransactionFilter());

      configureFilters();

      final logoutCompleted = authRepository.authStateChanges.firstWhere(
        (user) => user == null,
      );

      await authRepository.signOut();

      await logoutCompleted;

      await Future<void>.delayed(Duration.zero);

      await container.pump();

      expect(container.read(currentUserProvider), isNull);
      expect(readFilter(), const TransactionFilter());
    });
  });
}
