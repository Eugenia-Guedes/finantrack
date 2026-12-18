import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../categories/domain/models/financial_category.dart';
import '../../domain/models/financial_transaction.dart';

class TransactionListItem extends StatelessWidget {
  final FinancialTransaction transaction;
  final FinancialCategory? category;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  const TransactionListItem({
    super.key,
    required this.transaction,
    this.category,
    this.onEdit,
    this.onDelete,
  });

  Color _categoryColor() {
    final value = category?.color;

    if (value != null) {
      final normalized = value.replaceFirst('#', '');

      if (normalized.length == 6) {
        final parsed = int.tryParse(normalized, radix: 16);

        if (parsed != null) {
          return Color(0xFF000000 | parsed);
        }
      }
    }

    return transaction.isIncome ? AppColors.income : AppColors.expense;
  }

  IconData _categoryIcon() {
    switch (category?.icon) {
      case 'wallet':
        return Icons.account_balance_wallet_outlined;
      case 'work':
        return Icons.work_outline;
      case 'trending_up':
        return Icons.trending_up;
      case 'shopping_bag':
        return Icons.shopping_bag_outlined;
      case 'card_giftcard':
        return Icons.card_giftcard;
      case 'add_circle':
        return Icons.add_circle_outline;
      case 'home':
        return Icons.home_outlined;
      case 'restaurant':
        return Icons.restaurant;
      case 'directions_car':
        return Icons.directions_car_outlined;
      case 'favorite':
        return Icons.favorite_border;
      case 'school':
        return Icons.school_outlined;
      case 'sports_esports':
        return Icons.sports_esports_outlined;
      case 'shopping_cart':
        return Icons.shopping_cart_outlined;
      case 'subscriptions':
        return Icons.subscriptions_outlined;
      case 'receipt_long':
        return Icons.receipt_long_outlined;
      case 'account_balance':
        return Icons.account_balance_outlined;
      case 'flight':
        return Icons.flight;
      case 'remove_circle':
        return Icons.remove_circle_outline;
      default:
        return Icons.category_outlined;
    }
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

    final categoryColor = _categoryColor();

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: categoryColor.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(_categoryIcon(), color: categoryColor),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    transaction.description,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${category?.name ?? 'Categoria'} · $date',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  if (transaction.notes != null &&
                      transaction.notes!.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      transaction.notes!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                '$prefix ${formatter.format(transaction.amount)}',
                textAlign: TextAlign.end,
                style: theme.textTheme.titleSmall?.copyWith(
                  color: amountColor,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            if (onEdit != null || onDelete != null)
              PopupMenuButton<String>(
                tooltip: 'Opções da transação',
                onSelected: (value) {
                  if (value == 'edit') {
                    onEdit?.call();
                  }

                  if (value == 'delete') {
                    onDelete?.call();
                  }
                },
                itemBuilder: (context) => [
                  if (onEdit != null)
                    const PopupMenuItem(
                      value: 'edit',
                      child: Row(
                        children: [
                          Icon(Icons.edit_outlined),
                          SizedBox(width: 12),
                          Text('Editar'),
                        ],
                      ),
                    ),
                  if (onDelete != null)
                    const PopupMenuItem(
                      value: 'delete',
                      child: Row(
                        children: [
                          Icon(Icons.delete_outline, color: AppColors.expense),
                          SizedBox(width: 12),
                          Text(
                            'Excluir',
                            style: TextStyle(color: AppColors.expense),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}
