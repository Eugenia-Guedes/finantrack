import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../domain/models/recent_transaction.dart';

class RecentTransactionsList extends StatelessWidget {
  final List<RecentTransaction> transactions;

  const RecentTransactionsList({super.key, required this.transactions});

  IconData _getCategoryIcon(RecentTransaction transaction) {
    if (transaction.isIncome) {
      return Icons.work_outline;
    }

    switch (transaction.category) {
      case 'Alimentação':
        return Icons.shopping_cart_outlined;
      case 'Transporte':
        return Icons.directions_car_outlined;
      case 'Moradia':
        return Icons.home_outlined;
      case 'Saúde':
        return Icons.medical_services_outlined;
      case 'Lazer':
        return Icons.movie_outlined;
      default:
        return Icons.receipt_long_outlined;
    }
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
              const Padding(
                padding: EdgeInsets.all(24),
                child: Center(child: Text('Nenhuma transação registrada')),
              )
            else
              ...transactions.map((transaction) {
                final color = transaction.isIncome
                    ? AppColors.income
                    : AppColors.expense;

                final sign = transaction.isIncome ? '+' : '-';

                return Column(
                  children: [
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: color.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          _getCategoryIcon(transaction),
                          color: color,
                        ),
                      ),
                      title: Text(
                        transaction.description,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      subtitle: Text(
                        '${transaction.category} • '
                        '${DateFormat('dd/MM').format(transaction.date)}',
                      ),
                      trailing: Text(
                        '$sign ${CurrencyFormatter.format(transaction.amount)}',
                        style: TextStyle(
                          color: color,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    if (transaction != transactions.last)
                      const Divider(height: 1),
                  ],
                );
              }),
          ],
        ),
      ),
    );
  }
}
