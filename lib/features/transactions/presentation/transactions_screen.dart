import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:finantrack/features/categories/domain/models/financial_category.dart';
import 'package:finantrack/features/categories/presentation/providers/category_provider.dart';
import 'package:finantrack/features/transactions/data/repositories/transaction_error_mapper.dart';
import 'package:finantrack/features/transactions/presentation/providers/transaction_filter_provider.dart';
import 'package:finantrack/features/transactions/presentation/providers/transaction_provider.dart';
import 'package:finantrack/features/transactions/presentation/providers/transaction_summary_provider.dart';
import 'package:finantrack/features/transactions/presentation/widgets/transaction_empty_state.dart';
import 'package:finantrack/features/transactions/presentation/widgets/transaction_filters.dart';
import 'package:finantrack/features/transactions/presentation/widgets/transaction_list_item.dart';
import 'package:finantrack/features/transactions/presentation/widgets/transaction_summary_cards.dart';
import 'package:finantrack/features/transactions/domain/models/financial_transaction.dart';
import 'package:finantrack/features/transactions/presentation/screens/transaction_form_screen.dart';
import 'package:finantrack/features/transactions/presentation/widgets/delete_transaction_dialog.dart';
import 'package:finantrack/features/auth/presentation/providers/auth_provider.dart';

class TransactionsScreen extends ConsumerStatefulWidget {
  const TransactionsScreen({super.key});

  @override
  ConsumerState<TransactionsScreen> createState() => _TransactionsScreenState();
}

class _TransactionsScreenState extends ConsumerState<TransactionsScreen> {
  int _sessionVersion = 0;

  Future<void> _openForm(
    BuildContext context,
    WidgetRef ref, {
    FinancialTransaction? transaction,
  }) async {
    final userId = ref.read(currentUserProvider)?.id;
    final sessionVersion = _sessionVersion;

    if (userId == null) {
      return;
    }

    if (transaction != null && transaction.userId != userId) {
      return;
    }

    if (ref.read(transactionControllerProvider).isLoading) {
      return;
    }

    ref.read(transactionControllerProvider.notifier).clearError();

    final result = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (context) => TransactionFormScreen(transaction: transaction),
      ),
    );

    if (!context.mounted || result != true) {
      return;
    }

    if (_sessionVersion != sessionVersion ||
        ref.read(currentUserProvider)?.id != userId) {
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          transaction == null
              ? 'Transação cadastrada com sucesso!'
              : 'Transação atualizada com sucesso!',
        ),
        backgroundColor: Colors.green.shade700,
      ),
    );
  }

  Future<void> _deleteTransaction(
    BuildContext context,
    WidgetRef ref,
    FinancialTransaction transaction,
  ) async {
    final currentUser = ref.read(currentUserProvider);
    final sessionVersion = _sessionVersion;

    if (currentUser == null || currentUser.id != transaction.userId) {
      return;
    }

    final operation = ref.read(transactionControllerProvider);

    if (operation.isLoading) {
      return;
    }

    final confirmed = await DeleteTransactionDialog.show(context, transaction);

    if (!context.mounted || !confirmed) {
      return;
    }

    final activeUser = ref.read(currentUserProvider);

    if (_sessionVersion != sessionVersion || activeUser?.id != currentUser.id) {
      return;
    }

    if (ref.read(transactionControllerProvider).isLoading) {
      return;
    }

    final controller = ref.read(transactionControllerProvider.notifier);

    controller.clearError();

    final success = await controller.deleteTransaction(transaction.id);

    if (!context.mounted) {
      return;
    }

    if (_sessionVersion != sessionVersion ||
        ref.read(currentUserProvider)?.id != currentUser.id) {
      return;
    }

    final messenger = ScaffoldMessenger.of(context);

    if (success) {
      messenger.showSnackBar(
        SnackBar(
          content: const Text('Transação excluída com sucesso!'),
          backgroundColor: Colors.green.shade700,
        ),
      );
    } else {
      final state = ref.read(transactionControllerProvider);

      messenger.showSnackBar(
        SnackBar(
          content: Text(
            state.error?.toString() ?? 'Não foi possível excluir a transação.',
          ),
          backgroundColor: Theme.of(context).colorScheme.error,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(currentUserProvider.select((user) => user?.id), (
      previous,
      next,
    ) {
      if (previous != next) {
        _sessionVersion++;
      }
    });

    final theme = Theme.of(context);

    final operation = ref.watch(transactionControllerProvider);

    final isProcessing = operation.isLoading;

    final transactions = ref.watch(filteredTransactionsProvider);

    final summary = ref.watch(filteredTransactionSummaryProvider);

    final categories = ref.watch(visibleCategoriesProvider);

    final filter = ref.watch(transactionFilterProvider);

    final categoryMap = <String, FinancialCategory>{
      for (final category in categories.asData?.value ?? <FinancialCategory>[])
        category.id: category,
    };

    return RefreshIndicator(
      onRefresh: () async {
        ref.invalidate(categoriesProvider);
        ref.invalidate(transactionsProvider);

        try {
          await ref.read(transactionsProvider.future);
        } catch (_) {
          // O erro será apresentado pelo estado
          // de erro do provider na interface.
        }
      },
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(24),
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Minhas transações',
                      style: theme.textTheme.headlineMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Gerencie suas receitas e despesas.',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Atualizar transações',
                onPressed: () {
                  ref.invalidate(transactionsProvider);
                  ref.invalidate(categoriesProvider);
                },
                icon: const Icon(Icons.refresh),
              ),
            ],
          ),

          const SizedBox(height: 16),
          Align(
            alignment: Alignment.centerRight,
            child: FilledButton.icon(
              onPressed: isProcessing ? null : () => _openForm(context, ref),
              icon: const Icon(Icons.add),
              label: const Padding(
                padding: EdgeInsets.symmetric(vertical: 12),
                child: Text('Nova transação'),
              ),
            ),
          ),
          const SizedBox(height: 24),
          summary.when(
            skipLoadingOnRefresh: false,
            skipLoadingOnReload: false,
            data: (value) => TransactionSummaryCards(summary: value),
            loading: () => const Padding(
              padding: EdgeInsets.all(24),
              child: Center(child: CircularProgressIndicator()),
            ),
            error: (error, stackTrace) => const SizedBox.shrink(),
          ),
          const SizedBox(height: 24),
          const TransactionFilters(),
          if (isProcessing) ...[
            const SizedBox(height: 16),
            const LinearProgressIndicator(),
          ],
          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(
                child: Text(
                  'Histórico de transações',
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              if (transactions.asData != null)
                Text(
                  '${transactions.asData!.value.length}'
                  ' registros',
                  style: theme.textTheme.bodySmall,
                ),
            ],
          ),
          const SizedBox(height: 16),
          transactions.when(
            skipLoadingOnRefresh: false,
            skipLoadingOnReload: false,
            loading: () => const Padding(
              padding: EdgeInsets.all(48),
              child: Center(child: CircularProgressIndicator()),
            ),
            error: (error, stackTrace) => Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  Icon(
                    Icons.error_outline,
                    size: 48,
                    color: theme.colorScheme.error,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    TransactionErrorMapper.map(error),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  OutlinedButton.icon(
                    onPressed: () {
                      ref.invalidate(transactionsProvider);
                    },
                    icon: const Icon(Icons.refresh),
                    label: const Text('Tentar novamente'),
                  ),
                ],
              ),
            ),
            data: (items) {
              if (items.isEmpty) {
                return TransactionEmptyState(
                  hasFilters: filter.hasActiveFilters,
                  onCreate: isProcessing ? null : () => _openForm(context, ref),
                  onClearFilters: () {
                    ref.read(transactionFilterProvider.notifier).clearFilters();
                  },
                );
              }

              return Column(
                children: items.map((transaction) {
                  return TransactionListItem(
                    key: ValueKey(transaction.id),
                    transaction: transaction,
                    category: categoryMap[transaction.categoryId],
                    onEdit: isProcessing
                        ? null
                        : () =>
                              _openForm(context, ref, transaction: transaction),
                    onDelete: isProcessing
                        ? null
                        : () => _deleteTransaction(context, ref, transaction),
                  );
                }).toList(),
              );
            },
          ),
        ],
      ),
    );
  }
}
