import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import 'package:finantrack/core/theme/app_colors.dart';
import 'package:finantrack/features/transactions/domain/models/financial_transaction.dart';

class DeleteTransactionDialog extends StatelessWidget {
  final FinancialTransaction transaction;

  const DeleteTransactionDialog({super.key, required this.transaction});

  static Future<bool> show(
    BuildContext context,
    FinancialTransaction transaction,
  ) async {
    final result = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (context) => DeleteTransactionDialog(transaction: transaction),
    );

    return result ?? false;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final formatter = NumberFormat.currency(
      locale: 'pt_BR',
      symbol: 'R\$',
      decimalDigits: 2,
    );

    final date = DateFormat('dd/MM/yyyy').format(transaction.transactionDate);

    final amountColor = transaction.isIncome
        ? AppColors.income
        : AppColors.expense;

    final prefix = transaction.isIncome ? '+' : '−';

    return AlertDialog(
      icon: Icon(
        Icons.delete_outline,
        color: theme.colorScheme.error,
        size: 40,
      ),
      title: const Text('Excluir transação?'),
      content: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 400),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Tem certeza de que deseja excluir '
                'esta transação?',
              ),
              const SizedBox(height: 20),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: theme.colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Descrição', style: theme.textTheme.bodySmall),
                    const SizedBox(height: 4),
                    Text(
                      transaction.description,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const Divider(height: 24),
                    Text('Valor', style: theme.textTheme.bodySmall),
                    const SizedBox(height: 4),
                    Text(
                      '$prefix ${formatter.format(transaction.amount)}',
                      style: theme.textTheme.titleLarge?.copyWith(
                        color: amountColor,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text('Data: $date', style: theme.textTheme.bodyMedium),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Esta ação não poderá ser desfeita.',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.error,
                ),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () {
            Navigator.of(context).pop(false);
          },
          child: const Text('Cancelar'),
        ),
        FilledButton.icon(
          style: FilledButton.styleFrom(
            backgroundColor: theme.colorScheme.error,
            foregroundColor: theme.colorScheme.onError,
          ),
          onPressed: () {
            Navigator.of(context).pop(true);
          },
          icon: const Icon(Icons.delete_outline),
          label: const Text('Excluir'),
        ),
      ],
    );
  }
}
