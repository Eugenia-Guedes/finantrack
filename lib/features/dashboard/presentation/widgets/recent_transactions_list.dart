import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../domain/models/recent_transaction.dart';
import '../../../categories/presentation/utils/category_catalog.dart';

class RecentTransactionsList extends StatelessWidget {
  final List<RecentTransaction> transactions;

  const RecentTransactionsList({super.key, required this.transactions});

  IconData _getCategoryIcon(RecentTransaction transaction) {
    return CategoryCatalog.iconFor(transaction.categoryIcon);
  }

  Widget _buildTransaction(
    BuildContext context,
    RecentTransaction transaction,
  ) {
    final theme = Theme.of(context);

    final color = transaction.isIncome ? AppColors.income : AppColors.expense;

    final categoryColor = CategoryCatalog.colorFor(transaction.categoryColor);

    final sign = transaction.isIncome ? '+' : '-';

    final amount = '$sign ${CurrencyFormatter.format(transaction.amount)}';

    final date = DateFormat('dd/MM/yyyy').format(transaction.date);

    final categoryIcon = Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        color: categoryColor.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Icon(
        _getCategoryIcon(transaction),
        color: categoryColor,
        size: 22,
      ),
    );

    final description = Text(
      transaction.description,
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
      style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
    );

    final details = Text(
      '${transaction.category} • $date',
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
      style: theme.textTheme.bodySmall,
    );

    final amountWidget = FittedBox(
      fit: BoxFit.scaleDown,
      alignment: Alignment.centerRight,
      child: Text(
        amount,
        style: theme.textTheme.bodyMedium?.copyWith(
          color: color,
          fontWeight: FontWeight.bold,
        ),
      ),
    );

    return Padding(
      key: ValueKey('recent-transaction-${transaction.id}'),
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isCompact = constraints.maxWidth < 420;

          if (isCompact) {
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                categoryIcon,

                const SizedBox(width: 12),

                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      description,

                      const SizedBox(height: 4),

                      details,

                      const SizedBox(height: 8),

                      Align(
                        alignment: Alignment.centerLeft,
                        child: amountWidget,
                      ),
                    ],
                  ),
                ),
              ],
            );
          }

          return Row(
            children: [
              categoryIcon,

              const SizedBox(width: 12),

              Expanded(
                flex: 3,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [description, const SizedBox(height: 4), details],
                ),
              ),

              const SizedBox(width: 16),

              Expanded(flex: 2, child: amountWidget),
            ],
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: 12,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text('Últimas transações', style: theme.textTheme.titleLarge),

                TextButton(
                  onPressed: () {
                    context.go('/transactions');
                  },
                  child: const Text('Ver todas'),
                ),
              ],
            ),

            const SizedBox(height: 12),

            if (transactions.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 24),
                child: Center(
                  child: Column(
                    children: [
                      Icon(
                        Icons.receipt_long_outlined,
                        size: 48,
                        color: theme.colorScheme.outline,
                      ),

                      const SizedBox(height: 12),

                      const Text(
                        'Nenhuma transação registrada',
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              )
            else
              for (var index = 0; index < transactions.length; index++) ...[
                _buildTransaction(context, transactions[index]),

                if (index < transactions.length - 1) const Divider(height: 1),
              ],
          ],
        ),
      ),
    );
  }
}
