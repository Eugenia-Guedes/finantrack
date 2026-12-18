import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/services/supabase_service.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../data/repositories/supabase_transaction_repository.dart';
import '../../data/repositories/transaction_error_mapper.dart';
import '../../domain/models/financial_transaction.dart';
import '../../domain/models/transaction_input.dart';
import '../../domain/repositories/transaction_repository.dart';
import '../../domain/utils/transaction_validators.dart';
import 'transaction_filter_provider.dart';

final transactionRepositoryProvider = Provider<TransactionRepository>((ref) {
  return SupabaseTransactionRepository(SupabaseService.client);
});

final transactionsProvider =
    FutureProvider.autoDispose<List<FinancialTransaction>>((ref) async {
      final userId = ref.watch(currentUserProvider.select((user) => user?.id));

      if (userId == null) {
        return <FinancialTransaction>[];
      }

      final repository = ref.watch(transactionRepositoryProvider);

      const pageSize = 100;

      final transactions = <FinancialTransaction>[];

      var offset = 0;

      while (true) {
        final page = await repository.getTransactions(
          limit: pageSize,
          offset: offset,
        );

        if (!ref.mounted) {
          return <FinancialTransaction>[];
        }

        final currentUserId = ref.read(currentUserProvider)?.id;

        if (currentUserId != userId) {
          return <FinancialTransaction>[];
        }

        transactions.addAll(page);

        if (page.length < pageSize) {
          break;
        }

        offset += page.length;
      }

      return List.unmodifiable(transactions);
    });

final visibleTransactionsProvider =
    Provider.autoDispose<AsyncValue<List<FinancialTransaction>>>((ref) {
      final userId = ref.watch(currentUserProvider.select((user) => user?.id));

      if (userId == null) {
        return const AsyncData(<FinancialTransaction>[]);
      }

      final transactions = ref.watch(transactionsProvider);

      if (transactions.isLoading) {
        return const AsyncLoading();
      }

      if (transactions.hasError) {
        return AsyncError(
          transactions.error!,
          transactions.stackTrace ?? StackTrace.current,
        );
      }

      final items = transactions.asData?.value ?? <FinancialTransaction>[];

      return AsyncData(
        List.unmodifiable(
          items.where((transaction) => transaction.userId == userId),
        ),
      );
    });

final filteredTransactionsProvider =
    Provider.autoDispose<AsyncValue<List<FinancialTransaction>>>((ref) {
      final transactions = ref.watch(visibleTransactionsProvider);

      final filter = ref.watch(transactionFilterProvider);

      return transactions.whenData((items) {
        final search = filter.search.trim().toLowerCase();

        return items
            .where((transaction) {
              if (filter.type != null && transaction.type != filter.type) {
                return false;
              }

              if (filter.categoryId != null &&
                  transaction.categoryId != filter.categoryId) {
                return false;
              }

              final date = FinancialTransaction.formatDate(
                transaction.transactionDate,
              );

              if (filter.startDate != null) {
                final start = FinancialTransaction.formatDate(
                  filter.startDate!,
                );

                if (date.compareTo(start) < 0) {
                  return false;
                }
              }

              if (filter.endDate != null) {
                final end = FinancialTransaction.formatDate(filter.endDate!);

                if (date.compareTo(end) > 0) {
                  return false;
                }
              }

              if (search.isNotEmpty) {
                final description = transaction.description.toLowerCase();

                final notes = transaction.notes?.toLowerCase() ?? '';

                if (!description.contains(search) && !notes.contains(search)) {
                  return false;
                }
              }

              return true;
            })
            .toList(growable: false);
      });
    });

final transactionControllerProvider =
    NotifierProvider<TransactionController, AsyncValue<void>>(
      TransactionController.new,
    );

class TransactionController extends Notifier<AsyncValue<void>> {
  int _operationVersion = 0;

  @override
  AsyncValue<void> build() {
    ref.watch(currentUserProvider.select((user) => user?.id));

    _operationVersion++;

    return const AsyncData(null);
  }

  Future<bool> createTransaction(TransactionInput input) async {
    if (state.isLoading) {
      return false;
    }

    final validationError = TransactionValidators.validateInput(input);

    if (validationError != null) {
      state = AsyncError(validationError, StackTrace.current);

      return false;
    }

    return _execute((repository) async {
      await repository.createTransaction(input);
    });
  }

  Future<bool> updateTransaction(String id, TransactionInput input) async {
    if (state.isLoading) {
      return false;
    }

    final validationError = TransactionValidators.validateInput(input);

    if (validationError != null) {
      state = AsyncError(validationError, StackTrace.current);

      return false;
    }

    return _execute((repository) async {
      await repository.updateTransaction(id, input);
    });
  }

  Future<bool> deleteTransaction(String id) async {
    return _execute((repository) async {
      await repository.deleteTransaction(id);
    });
  }

  Future<bool> _execute(
    Future<void> Function(TransactionRepository repository) operation,
  ) async {
    if (state.isLoading) {
      return false;
    }

    final userId = ref.read(currentUserProvider)?.id;

    if (userId == null) {
      state = AsyncError(
        'Entre na sua conta para continuar.',
        StackTrace.current,
      );

      return false;
    }

    final version = ++_operationVersion;

    state = const AsyncLoading();

    bool isCurrentOperation() {
      return ref.mounted &&
          version == _operationVersion &&
          ref.read(currentUserProvider)?.id == userId;
    }

    try {
      final repository = ref.read(transactionRepositoryProvider);

      await operation(repository);

      if (!isCurrentOperation()) {
        return false;
      }

      ref.invalidate(transactionsProvider);

      state = const AsyncData(null);

      return true;
    } catch (error, stackTrace) {
      if (!isCurrentOperation()) {
        return false;
      }

      state = AsyncError(TransactionErrorMapper.map(error), stackTrace);

      return false;
    }
  }

  void clearError() {
    if (!state.isLoading) {
      state = const AsyncData(null);
    }
  }
}
